package br.corridamaluca;

import android.bluetooth.BluetoothAdapter;
import android.bluetooth.BluetoothDevice;
import android.content.ComponentName;
import android.content.Context;
import android.content.Intent;
import android.content.ServiceConnection;
import android.os.Build;
import android.os.IBinder;
import android.os.Parcel;
import android.util.Log;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

/**
 * Vibra o controle do Xbox na Fire TV. O sistema dela nao reconhece os motores do controle, entao o comando
 * (relatorio HID 3) vai direto pelo servico Bluetooth, que so pede a permissao BLUETOOTH_ADMIN.
 * O numero do comando muda entre versoes do Android: so foi conferido na 11 (SDK 30), e fora dela nada e enviado.
 */
public final class Vibra {
    private static final String TAG = "Vibra";
    private static final String SERVICE = "android.bluetooth.IBluetoothHidHost";
    private static final int SET_REPORT = 12;
    private static final int OUTPUT = 2;
    private static final ExecutorService QUEUE = Executors.newSingleThreadExecutor();
    private static volatile IBinder hid;

    private Vibra() {}

    public static boolean start(Context any) {
        if (Build.VERSION.SDK_INT != 30) {
            return false;
        }
        try {
            Intent i = new Intent(SERVICE).setComponent(
                    new ComponentName("com.android.bluetooth", "com.android.bluetooth.hid.HidHostService"));
            return any.getApplicationContext().bindService(i, new ServiceConnection() {
                @Override
                public void onServiceConnected(ComponentName n, IBinder b) {
                    hid = b;
                    Log.i(TAG, "pronto");
                }

                @Override
                public void onServiceDisconnected(ComponentName n) {
                    hid = null;
                }
            }, Context.BIND_AUTO_CREATE);
        } catch (Throwable t) {
            Log.w(TAG, "sem vibracao: " + t);
            return false;
        }
    }

    /** Forcas de 0 a 100; duracao em milissegundos (ate 2550). */
    public static void buzz(int strong, int weak, int ms) {
        final String report = String.format("03030000%02X%02X%02X0000", clamp(strong, 100), clamp(weak, 100),
                clamp(ms / 10, 255));
        QUEUE.execute(() -> send(report));
    }

    private static int clamp(int v, int max) {
        return Math.max(0, Math.min(max, v));
    }

    private static void send(String report) {
        IBinder b = hid;
        BluetoothAdapter bt = BluetoothAdapter.getDefaultAdapter();
        if (b == null || bt == null) {
            return;
        }
        try {
            for (BluetoothDevice d : bt.getBondedDevices()) {
                String name = d.getName();
                if (name == null || !name.toLowerCase().contains("xbox")) {
                    continue;
                }
                Parcel in = Parcel.obtain();
                Parcel out = Parcel.obtain();
                try {
                    in.writeInterfaceToken(SERVICE);
                    in.writeInt(1);
                    d.writeToParcel(in, 0);
                    in.writeByte((byte) OUTPUT);
                    in.writeString(report);
                    b.transact(SET_REPORT, in, out, 0);
                    out.readException();
                } finally {
                    in.recycle();
                    out.recycle();
                }
            }
        } catch (Throwable t) {
            Log.w(TAG, "falhou: " + t);
        }
    }
}

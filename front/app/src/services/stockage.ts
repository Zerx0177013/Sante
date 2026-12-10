import { Preferences } from '@capacitor/preferences';

export async function lire<T>(cle: string, defaut: T, valide: (x: unknown) => x is T): Promise<T>{
    const { value } = await Preferences.get({ key: cle });
    if (value == null) return defaut;
    try {
        const data : unknown = JSON.parse(value);
        return valide(data) ? data : defaut;
    } catch (error) {
        return defaut;
    }
}

export async function ecrire<T>(cle: string, valeur: T): Promise<void>{
    try {
        const text = JSON.stringify(valeur);
        await Preferences.set({ key: cle , value: text });
    } catch (error) {
        throw error;
    }
}
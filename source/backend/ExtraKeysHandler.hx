package backend;

import flixel.input.keyboard.FlxKey;

class ExtraKeysHandler
{
	public static var data(get, null):Dynamic;
	static function get_data():Dynamic
	{
		if (data == null) data = haxe.Json.parse(Paths.getTextFromFile('data/extrakeys.json'));
		return data;
	}

	// 3 = 4 teclas (juego normal)
	public static function mania():Int
	{
		if (PlayState.instance == null || PlayState.SONG == null || PlayState.SONG.mania == null) return 3;
		return Std.int(FlxMath.bound(PlayState.SONG.mania, data.minKeys, data.maxKeys));
	}

	public static inline function keys():Int return mania() + 1;
	public static inline function isExtra():Bool return mania() != 3;

	static function index(column:Int):Int
		return data.keys[mania()].notes[column % keys()];

	public static function anim(column:Int):Dynamic
		return data.animations[index(column)];

	// columna base (0-3) para splashes
	public static function direction(column:Int):Int
	{
		if (!isExtra()) return column % 4;
		return ['LEFT', 'DOWN', 'UP', 'RIGHT'].indexOf(anim(column).sing);
	}

	public static function colors(column:Int):Array<FlxColor>
	{
		var pixel:Bool = PlayState.isPixelStage;
		if (!isExtra()) return pixel ? ClientPrefs.data.arrowRGBPixel[column % 4] : ClientPrefs.data.arrowRGB[column % 4];
		var list:Array<Dynamic> = pixel ? data.pixelNoteColors : data.colors;
		var c:Dynamic = list[index(column)];
		return [CoolUtil.colorFromString(c.inner), CoolUtil.colorFromString(c.border), CoolUtil.colorFromString(c.outline)];
	}

	public static function scale():Float
		return PlayState.isPixelStage ? data.pixelScales[mania()] : data.scales[mania()];

	// registra las teclas fisicas de esta cantidad de teclas y devuelve sus nombres
	public static function setupControls():Array<String>
	{
		if (!isExtra()) return ['note_left', 'note_down', 'note_up', 'note_right'];
		var names:Array<String> = [];
		for (i in 0...keys())
		{
			var name:String = 'ek_${mania()}_$i';
			var codes:Array<Int> = data.keybinds[mania()][i];
			ClientPrefs.keyBinds.set(name, [for (code in codes) (cast code : FlxKey)]);
			names.push(name);
		}
		return names;
	}
}

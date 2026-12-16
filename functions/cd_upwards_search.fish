function cd_upwards_search --description 'Switches to the lowest directory which is upwards of current directory and matches the argument' --argument s
    if test "$(count $argv)" -eq 0
        echo "No arguments passed, do nothing." >&2
        return 1
    end

    if test "$(count $argv)" -gt 1
        echo "Too many arguments passed ($(count $argv)), expected exactly 1, do nothing." >&2
        return 1
    end

    if test -z "$s"
        echo "Empty argument passed, do nothing." >&2
        return 1
    end

    # matching "h*me" using globs is allowed and useful, but "**" matches everything and is likely unintentional
    if string match --quiet --regex -- '^\*+$' $s
        echo "Argument $s consists only of '*', which matches everything, do nothing." >&2
        return 1
    end

    if string match --quiet --entire --regex -- / $s
        echo "Argument $s contains '/', abort." >&2
        return 1
    end
    set --function new_dir $(path dirname $(pwd))
    if not string match --quiet --entire -- $s $new_dir
        echo "The path above ($new_dir) doesn't contain $s, do nothing." >&2
        return 1
    end

    # this can't fail because the last 2 checks guarantee that it will be found
    while not string match --quiet --entire -- $s $(path basename $new_dir)
        set --function new_dir $(path dirname $new_dir)
    end

    cd -- $new_dir
end

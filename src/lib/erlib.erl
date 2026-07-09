-module(erlib).
-export([ping/0]).

ping() ->
    dir = file:list_dir("."),
    io:fwrite(dir, []).

% get_dir_files(Path) ->
%     case file:list_dir(Path) of
%         {ok, Files} -> [Files];
%         {error, _} -> []
%     end.

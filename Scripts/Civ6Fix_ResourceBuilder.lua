-- YnAMP's map script swaps ResourceBuilder.CanHaveResource for its own function and keeps the game's
-- as OldCanHaveResource. Its function only works during map generation; later callers (Harmony in
-- Diversity's guaranteed strategic resources, Sukritact's Oceans) fail in it. Put the game's back.
if ResourceBuilder and ResourceBuilder.OldCanHaveResource then
	ResourceBuilder.CanHaveResource = ResourceBuilder.OldCanHaveResource
	print("Civ6Fix: restored the game's ResourceBuilder.CanHaveResource")
end

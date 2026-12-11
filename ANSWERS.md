# Lab 2 – Answers

**1. Why does fetchPosts() return Future<List<Post>> and not List<Post>?**
Because the posts come from the internet and that takes time. The function can't give the list right away, so it gives a Future, kind of a promise that the list will come later. Meanwhile the app keeps working and shows the spinner instead of freezing.

**2. What would happen if you called fetchPosts() inside build()?**
build() runs again on every setState, hot reload or screen rotation, so the app would send a new request every time. That means a lot of extra traffic, the list keeps reloading, and it can even turn into a loop. That's why I create the future once in initState and keep it in _postsFuture.

**3. What does jsonDecode return for /posts, and why do we need Post.fromJson?**
For /posts it returns a List<dynamic>, and every item inside is a Map<String, dynamic>. A map has no real types, so a typo like post['titel'] only breaks when the app runs. With Post.fromJson every map becomes a Post object with real fields, so the editor and the compiler catch these mistakes for me.

**4. Which three states must FutureBuilder handle?**
Waiting – show the spinner. Error – show the error message with a Retry button. Data – show the list of posts. The error state also appears when the request fails, for example with a wrong URL like /postsXYZ (404) or with no internet.

**5. GET succeeded with 200, POST with 201. What is the difference?**
200 (OK) just means the request worked and the server sent back what I asked for. 201 (Created) means it worked and the server also created something new, here the new post that came back with id 101.

**6. Why is it unsafe to put an AI API key inside the app's code?**
Anything inside the app can be pulled out of the APK, and if it's in the code it also ends up in the Git history, which is public in my repo. Someone could take the key and use my account and quota. So I keep the key in dart_defines.json, which is in .gitignore, and pass it with --dart-define. Even then it's compiled into the APK, so a real app should keep the key on a backend server.

## Use of AI tools
I used Claude Code to generate most of the code from the lab instructions, including the Ask AI screen with the Gemini API. I reviewed and tested it on the emulator, and I had it fix things it missed at first, like blocking a second send while a request is running and showing clear messages for errors like 503 when Gemini was busy.

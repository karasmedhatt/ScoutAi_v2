# إعداد Supabase Storage Policies للـ images bucket

## 📍 الوصول للإعدادات

1. افتح **Supabase Dashboard**: https://app.supabase.com
2. اختار مشروعك
3. من القائمة الجانبية: **Storage** → اضغط على bucket **images**
4. اضغط على تاب **Policies** (في الأعلى)

---

## ✅ Policy 1: للمستخدمين المسجلين (Authenticated)

**الهدف:** السماح للمستخدمين المسجلين برفع وتعديل وحذف ومشاهدة الصور

### الخطوات:

1. اضغط **New Policy**
2. اختار **For full customization**
3. املأ البيانات:

```
Policy name: Authenticated users full access
```

4. **Allowed operations** - علّم على الكل:
   - ✅ SELECT (المشاهدة)
   - ✅ INSERT (الرفع)
   - ✅ UPDATE (التعديل)
   - ✅ DELETE (الحذف)

5. **Target roles:**
   ```
   authenticated
   ```

6. **Policy definition (USING expression):**
   ```sql
   true
   ```

7. **WITH CHECK expression:**
   ```sql
   true
   ```

8. اضغط **Save** ✅

---

## 👁️ Policy 2: للعامة (Public)

**الهدف:** السماح لأي شخص بمشاهدة الصور فقط

### الخطوات:

1. اضغط **New Policy** تاني
2. اختار **For full customization**
3. املأ البيانات:

```
Policy name: Public read access
```

4. **Allowed operations** - علّم على واحدة بس:
   - ✅ SELECT (المشاهدة فقط)
   - ❌ INSERT
   - ❌ UPDATE
   - ❌ DELETE

5. **Target roles:**
   ```
   public
   ```

6. **Policy definition (USING expression):**
   ```sql
   true
   ```

7. اضغط **Save** ✅

---

## 🎯 النتيجة النهائية

بعد ما تخلص هيكون عندك **2 Policies**:

| Policy Name | Target Roles | Operations | الوصف |
|------------|-------------|-----------|-------|
| Authenticated users full access | `authenticated` | SELECT, INSERT, UPDATE, DELETE | المستخدمين المسجلين يقدروا يرفعوا ويعدلوا ويحذفوا |
| Public read access | `public` | SELECT | أي حد يقدر يشوف الصور |

---

## 🧪 الاختبار

بعد ما تضيف الـ Policies:

1. ارجع للتطبيق
2. افتح **Edit Profile**
3. جرب ترفع صورة بروفايل أو كوفر
4. اضغط **Save**
5. لازم يشتغل بدون أي error 403! ✅

---

## ⚠️ ملاحظات مهمة

- **لو عايز أمان أكتر:** ممكن تبدل `true` بـ conditions أكثر تحديداً
- **مثال للأمان المتقدم:** 
  ```sql
  -- بدل true في authenticated policy:
  auth.uid()::text = (storage.foldername(name))[1]
  -- ده بيضمن إن كل user يقدر يرفع في folder بتاعه بس
  ```

لكن للبداية، استخدام `true` كويس عشان تتأكد إن كل حاجة شغالة!

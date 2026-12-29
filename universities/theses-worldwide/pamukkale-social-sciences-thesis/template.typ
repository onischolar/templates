#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let info(k)=if meta.at(k,default:none)==none{""}else{str(meta.at(k))}
  let named=not meta.is_blind
  let private(k)=if named{info(k)}else{""}
  let doctor=info("degree_type")=="doctor"
  let paper=info("submission")=="print"
  let degree=if doctor{[Doktora Tezi]}else{[Yüksek Lisans Tezi]}
  let degree-en=if doctor{[Doctoral Thesis]}else{[Master Thesis]}
  let up(t)=upper(t.replace("i","İ").replace("ı","I"))
  let name(t,last-first:false)={
    let a=t.split(" ")
    if a.len()>1{
      if last-first{upper(a.last())+", "+a.slice(0,-1).join(" ")}else{a.slice(0,-1).join(" ")+" "+upper(a.last())}
    }else{t}
  }
  let student=if named{meta.authors.map(a=>name(a.name)).join(", ")}else{""}
  let student-reverse=if named{meta.authors.map(a=>name(a.name,last-first:true)).join(", ")}else{""}
  let fresh()=pagebreak(weak:true)
  let lead=8.7pt
  let as-text(c)=if c.has("text"){c.text}else if c.has("children"){c.children.map(as-text).join()}else{""}
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,lang:"tr",region:"TR",size:12pt,fill:black,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:lead,spacing:lead,first-line-indent:(amount:1.25cm,all:true))
  set page(paper:"a4",margin:(left:4cm,right:2cm,top:2.5cm,bottom:2.5cm),numbering:none)
  show link:set text(fill:black)
  let cl(c,size:12pt,bold:false)=block(width:100%,above:0pt,below:0pt,{
    set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
    align(center,text(size:size,weight:if bold{"bold"}else{"regular"},c))
  })
  let mark(on)=box(width:9pt,height:9pt,baseline:0pt,{
    rect(width:9pt,height:9pt,stroke:.55pt)
    if on{
      place(top+left,dx:1pt,dy:1pt,line(start:(0pt,3pt),end:(2pt,6pt),stroke:.8pt))
      place(top+left,dx:3pt,dy:1pt,line(start:(0pt,6pt),end:(5pt,0pt),stroke:.8pt))
    }
  })
  // Cover graphics are supplied by the user only when legally authorised.
  let logo(key,alt)=block(width:26mm,height:26mm,align(center+horizon,{
    show image:set image(width:26mm,alt:alt)
    set figure(numbering:none,outlined:false)
    show figure:f=>f.body
    if has(key){s(key)}
  }))
  {
    set text(fill:cmyk(100%,79%,2%,25%))
    grid(columns:(26mm,1fr,26mm),column-gutter:5pt,align:center+horizon,
      logo("logo","Pamukkale Üniversitesi"),
      block(width:100%,{
        cl([T.C.],bold:true,size:10pt)
        cl([PAMUKKALE ÜNİVERSİTESİ],bold:true,size:10pt)
        cl([SOSYAL BİLİMLER ENSTİTÜSÜ],bold:true,size:10pt)
        cl([#up(info("department")) ANABİLİM DALI],bold:true,size:10pt)
      }),
      logo("institute-logo","Pamukkale Üniversitesi Sosyal Bilimler Enstitüsü"))
    line(length:100%,stroke:2pt+if doctor{cmyk(14%,96%,75%,51%)}else{cmyk(100%,79%,2%,25%)})
    v(2cm)
    cl(up(meta.title),size:14pt,bold:true)
    v(1fr)
    cl([Öğrencinin])
    cl(student,bold:true)
    v(1fr)
    cl([#info("month") #info("year")],bold:true)
    cl([DENİZLİ],bold:true)
    v(1cm)
  }
  fresh()
  if paper{block(height:1pt);pagebreak()}
  v(3.5cm)
  cl(up(meta.title),size:14pt,bold:true)
  v(1fr)
  cl([Pamukkale Üniversitesi],bold:true)
  cl([Sosyal Bilimler Enstitüsü],bold:true)
  cl([#info("department") Ana Bilim Dalı])
  if info("program")!=""{cl([#info("program") Programı])}
  cl(degree)
  v(1fr)
  cl(student,bold:true)
  v(2cm)
  cl([Danışman: #private("advisor")],bold:true)
  v(1fr)
  cl([#info("month") #info("year")],bold:true)
  cl([DENİZLİ],bold:true)
  v(1.5cm)
  fresh()
  let title(t,outlined:true)={
    set heading(numbering:none)
    show heading:set text(size:12pt,weight:"bold")
    show heading:set block(above:0pt,below:lead,sticky:true)
    align(center,heading(level:1,outlined:outlined,t))
  }
  v(1cm)
  title(if doctor{[DOKTORA TEZİ ONAY FORMU]}else{[YÜKSEK LİSANS TEZİ ONAY FORMU]},outlined:false)
  if named{
    if has("approval"){s("approval")}else{
      [#info("department") Ana Bilim Dalı #info("discipline") Bilim Dalı öğrencisi #student tarafından #private("advisor") yönetiminde hazırlanan “#meta.title” başlıklı tez, aşağıdaki jüri üyeleri tarafından #private("defense_date") tarihinde yapılan tez savunma sınavında başarılı bulunmuş ve #degree olarak kabul edilmiştir.]
      let sig(role,n)=block(width:100%,{
        set par(first-line-indent:0pt,justify:false)
        cl(role)
        v(8pt)
        cl(n)
        align(center,box(width:4cm,repeat[.]))
      })
      v(1.6cm)
      sig([Jüri Başkanı],private("chair"))
      v(1.6cm)
      let members=private("committee").split("\n").filter(x=>x!="")
      grid(columns:(1fr,1fr),column-gutter:2cm,row-gutter:1.5cm,align:center+top,
        sig([Jüri-Danışman],private("advisor")),sig([Jüri],members.at(0,default:"")),
        ..if doctor{(sig([Jüri],members.at(1,default:"")),sig([Jüri],members.at(2,default:"")))}else{()})
      v(1.5cm)
      [Pamukkale Üniversitesi Sosyal Bilimler Enstitüsü Yönetim Kurulunun #private("decision_date") tarih ve #private("decision_number") sayılı kararıyla onaylanmıştır.]
      v(1fr)
      cl(private("director"),bold:true)
      cl([Enstitü Müdürü],bold:true)
      v(1cm)
    }
  }else{[Kimlik bilgileri kör değerlendirme nüshasında çıkarılmıştır.]}
  fresh()
  align(horizon,block(width:100%,{
    if named{
      if has("ethics"){s("ethics")}else{
        [Bu tezin tasarımı, hazırlanması, yürütülmesi, araştırmalarının yapılması ve bulgularının analizlerinde bilimsel etiğe ve akademik kurallara özenle riayet edildiğini; bu çalışmanın doğrudan birincil ürünü olmayan bulguların, verilerin ve materyallerin bilimsel etiğe uygun olarak kaynak gösterildiğini ve alıntı yapılan çalışmalara atıfta bulunulduğunu beyan ederim.]
      }
      v(2cm)
      cl([İmza])
      cl(student)
    }else{[Bilimsel etik beyanında kimlik bilgileri kör değerlendirme nüshasında çıkarılmıştır.]}
  }))
  fresh()
  title([ÜRETKEN YAPAY ZEKÂ BEYAN FORMU],outlined:false)
  if named{
    if has("ai-declaration"){s("ai-declaration")}else{
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      strong[Yapay Zekâ Kullanım Durumu]
      parbreak()
      [#mark(private("ai_status")=="no") Tez çalışmamda üretken yapay zekâ (ÜYZ) kullanmadım.]
      parbreak()
      [#mark(private("ai_status")=="yes") Tez çalışmamda ÜYZ’yi aşağıda işaretlediğim amaçlarla kullandım.]
      v(12pt)
      [(ÜYZ kullandıysanız ilgili kutuyu işaretleyiniz. Birden fazla seçenek işaretlenebilir.)]
      let uses=if private("ai_status")=="yes"{private("ai_purposes").split(", ")}else{()}
      grid(columns:(1fr,1fr),column-gutter:8pt,row-gutter:10pt,align:left+top,
        ..(("translation","Çeviri amaçlı"),("grammar","Dil bilgisi, yazım ve noktalama denetimi"),
          ("terms","Kelime seçimi ve terim karşılıkları"),("editing","Anlatım ve cümle düzenleme"),
          ("citations","Atıf ve kaynakça düzenleme"),("data","Veri düzenleme, işleme ve analiz"),
          ("tables","Tablo, şekil ve grafik düzenleme"),("images","Görsel üretme ve düzenleme")).map(x=>[#mark(x.first() in uses) #x.last()]))
      v(10pt)
      [#mark(private("ai_status")=="yes" and private("ai_other")!="") Diğer (açıklayınız): #if private("ai_status")=="yes"{private("ai_other")}]
      parbreak()
      [Kullandığım ÜYZ araçları (adı ve sürümü): #if private("ai_status")=="yes"{private("ai_tools")}]
      v(14pt)
      strong[Beyan]
      parbreak()
      [Yukarıda işaretlediğim kullanımın tezimdeki tüm Üretken Yapay Zekâ kullanımını kapsadığını, tezin özgün fikir ve bulgularının bana ait olduğunu, Üretken Yapay Zekâ çıktılarını bilimsel doğruluk ve kaynak güvenilirliği bakımından denetlediğimi, tez metnini Üretken Yapay Zekâ’ya yazdırmadığımı, kullanımdan doğacak etik, idari, hukuki ve cezai sorumluluğu üstlendiğimi beyan ederim.]
      v(1fr)
      align(right,block({student;linebreak();[İmza]}))
    }
  }else{[Kimlik bilgileri kör değerlendirme nüshasında çıkarılmıştır.]}
  fresh()
  counter(page).update(1)
  set page(numbering:"i",number-align:right+top)
  title([ÖN SÖZ])
  if named{
    s("acknowledgements")
    if private("funding")!=""{parbreak();private("funding")}
  }else{[Kimlik bilgileri kör değerlendirme nüshasında çıkarılmıştır.]}
  fresh()
  let summary(en:false)={
    title(if en{[ABSTRACT]}else{[ÖZET]})
    cl(if en{upper(info("title_en"))}else{up(meta.title)},bold:true)
    v(12pt)
    cl(student-reverse)
    cl(if en{degree-en}else{degree})
    cl(if en{[#info("department_en") Department]}else{[#info("department") ABD]})
    if info(if en{"program_en"}else{"program"})!=""{cl(if en{[#info("program_en") Programme]}else{[#info("program") Programı]})}
    cl(if en{[Adviser of Thesis: #private("advisor_en")]}else{[Tez Yöneticisi: #private("advisor")]})
    v(12pt)
    cl(if en{[#info("month_en") #info("year"), #info("front_pages")+#info("main_pages") Pages]}else{[#info("month") #info("year"), #info("front_pages")+#info("main_pages") sayfa]})
    v(18pt)
    set par(first-line-indent:(amount:1.25cm,all:true),leading:1.8pt,spacing:1.8pt,justify:true)
    s(if en{"abstract-en"}else{"abstract"})
    v(12pt)
    let words=if en{meta.keywords_en_list}else{meta.keywords_list}
    if words.len()>0{set par(first-line-indent:0pt,justify:false);[#strong(if en{[Keywords:]}else{[Anahtar Kelimeler:]}) #words.join(", ")]}
  }
  if s("abstract") not in (none,[],[ ]) or meta.keywords_list.len()>0 {summary()}
  if s("abstract-en") not in (none,[],[ ]) or meta.keywords_en_list.len()>0 {
    fresh()
    {set text(lang:"en");summary(en:true)}
  }
  fresh()
  let special(c)=up(as-text(c)) in ("GİRİŞ","INTRODUCTİON","BULGULAR","TARTIŞMA","SONUÇ","SONUÇLAR","CONCLUSİON")
  let ordinal(n)=("BİRİNCİ","İKİNCİ","ÜÇÜNCÜ","DÖRDÜNCÜ","BEŞİNCİ","ALTINCI","YEDİNCİ","SEKİZİNCİ","DOKUZUNCU","ONUNCU").at(n - 1,default:str(n))
  title([İÇİNDEKİLER])
  {
    set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
    show outline.entry:e=>link(e.element.location(),block(width:100%,above:0pt,below:1.8pt,inset:(left:if e.level<=2{0pt}else{(e.level - 2)*6mm}),{
      let k=e.element
      let ch=k.numbering!=none and e.level==1
      if ch and not special(k.body){
        let n=counter(heading).at(k.location()).first()
        cl([#ordinal(n) BÖLÜM],bold:true)
        cl(up(as-text(k.body)),bold:true)
      }else{
        [#if k.numbering!=none and not special(k.body) and e.level>1 and counter(heading).at(k.location()).first()>0{e.prefix()} #if e.level==1{up(as-text(k.body))}else{k.body} #box(width:1fr,repeat[.]) #e.page()]
      }
    }))
    outline(title:none,depth:5)
  }
  context{
    for (t,k) in (([ŞEKİLLER DİZİNİ],image),([TABLOLAR DİZİNİ],table)){
      if query(figure.where(kind:k,outlined:true)).len()>0{
        fresh()
        title(t)
        set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
        align(right,[Sayfa])
        outline(title:none,target:figure.where(kind:k))
      }
    }
  }
  if has("symbols") or has("abbreviations"){
    fresh()
    title([SİMGE VE KISALTMALAR DİZİNİ])
    set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
    s("symbols")
    if has("abbreviations") and has("symbols"){parbreak()}
    s("abbreviations")
  }
  fresh()
  counter(page).update(1)
  set page(numbering:"1",number-align:right+top)
  counter(heading).update(0)
  set heading(numbering:"1.1.")
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Şekil])
  show figure.where(kind:table):set figure(supplement:[Tablo])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,{
    set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
    align(center,[#strong[#c.supplement #c.counter.display(c.numbering).] #c.body])
  })
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[Denklem])
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  {
    show heading:h=>{
      if h.level==1{
        fresh()
        if up(as-text(h.body)) in ("GİRİŞ","INTRODUCTİON"){counter(heading).update(0)}
        block(width:100%,above:0pt,below:lead,sticky:true,{
          if not special(h.body){
            cl([#ordinal(counter(heading).at(h.location()).first()) BÖLÜM],bold:true)
            v(lead)
          }
          cl(up(as-text(h.body)),bold:true)
        })
      }else{
        block(width:100%,above:lead,below:lead,sticky:true,{
          set par(first-line-indent:0pt,justify:false)
          [#box(width:1.25cm)#strong([#if counter(heading).at(h.location()).first()>0{numbering(h.numbering,..counter(heading).at(h.location()))} #h.body])]
        })
      }
    }
    s("body")
  }
  if has("bibliography") or has("bib_manual"){
    fresh()
    title([KAYNAKLAR])
    set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:true)
    if has("bibliography"){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:1.8pt,hanging-indent:1.25cm)}else{s("bib_manual")}
  }
  if has("appendix"){
    fresh()
    title([EKLER])
    fresh()
    counter(heading).update(0)
    set heading(numbering:"Ek-1",outlined:false)
    show heading.where(level:1):h=>{
      let n=counter(heading).at(h.location()).first()
      if n>1{fresh()}
      block(width:100%,above:0pt,below:lead,sticky:true,align(center,strong([Ek-#n. #h.body])))
    }
    s("appendix")
  }
  if has("index"){fresh();title([İNDEKS/DİZİN]);s("index")}
  if named and (has("cv") or has("vita")){
    fresh()
    title([ÖZGEÇMİŞ])
    if has("cv"){s("cv")}
    if has("vita") and s("vita")!=s("cv"){
      if has("cv"){parbreak()}
      s("vita")
    }
  }
  if paper{
    fresh()
    set page(numbering:none,header:none,footer:none)
    block(height:1pt)
  }
}

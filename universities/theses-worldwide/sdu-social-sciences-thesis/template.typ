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
  let degree=if doctor{[DOKTORA TEZİ]}else{[YÜKSEK LİSANS TEZİ]}
  let degree-en=if doctor{[Ph.D. Thesis]}else{[Master's Thesis]}
  let student=if named{meta.authors.map(a=>a.name).join(", ")}else{""}
  let up(t)=upper(t.replace("i","İ").replace("ı","I"))
  let fresh()=pagebreak(weak:true)
  let lead=8.7pt
  let single=1.8pt
  let as-text(c)=if c.has("text"){c.text}else if c.has("children"){c.children.map(as-text).join()}else{""}
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,lang:"tr",region:"TR",size:12pt,fill:black,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:lead,spacing:lead+6pt,first-line-indent:(amount:1.25cm,all:true))
  set page(paper:"a4",margin:(left:4cm,right:2.5cm,top:3cm,bottom:3cm),numbering:none)
  show link:set text(fill:black)
  let cl(c,size:12pt,bold:false,lines:2pt)=block(width:100%,above:0pt,below:0pt,{
    set par(first-line-indent:0pt,justify:false,leading:lines,spacing:lines)
    align(center,text(size:size,weight:if bold{"bold"}else{"regular"},c))
  })
  let mark(on)=box(width:8pt,height:8pt,baseline:0pt,{
    rect(width:8pt,height:8pt,stroke:.5pt)
    if on{
      place(top+left,dx:1pt,dy:1pt,line(start:(0pt,3pt),end:(2pt,5pt),stroke:.8pt))
      place(top+left,dx:3pt,dy:1pt,line(start:(0pt,5pt),end:(4pt,0pt),stroke:.8pt))
    }
  })
  // User supplies legally authorised marks; original files are not embedded in the template.
  let logo(k,alt,w:3cm)=block(width:w,height:w,align(center+horizon,{
    show image:set image(width:w,alt:alt)
    set figure(numbering:none,outlined:false)
    show figure:f=>f.body
    if has(k){s(k)}
  }))
  let uni-logo(w:3cm)=logo("logo","Süleyman Demirel Üniversitesi",w:w)
  let institute-logo(w:3cm)=logo("institute-logo","Süleyman Demirel Üniversitesi Sosyal Bilimler Enstitüsü",w:w)
  let header()=grid(columns:(2.7cm,1fr,2.7cm),align:center+horizon,column-gutter:4pt,
    uni-logo(w:2.7cm),block(width:100%,{
      cl([T.C.],bold:true,size:11pt)
      cl([SÜLEYMAN DEMİREL ÜNİVERSİTESİ],bold:true,size:11pt)
      cl([Sosyal Bilimler Enstitüsü Müdürlüğü],bold:true,size:11pt)
    }),institute-logo(w:2.7cm))
  // Re-create the official curved colour bands as simple original vector shapes.
  let colour=if doctor{cmyk(0%,100%,100%,0%)}else{cmyk(75%,0%,20%,0%)}
  {
    set page(margin:(left:2.5cm,right:2.5cm,top:.7cm,bottom:1.4cm),background:context{
      place(top+left,polygon(fill:colour,stroke:none,(0cm,1.1cm),(3cm,1.1cm),(6cm,1.7cm),(9cm,2.5cm),(12cm,3.4cm),(15cm,3.8cm),(18cm,3.5cm),(21cm,2.2cm),(21cm,2.5cm),(18cm,3.75cm),(15cm,4cm),(12cm,3.6cm),(9cm,2.7cm),(6cm,2.05cm),(3cm,1.8cm),(0cm,1.8cm)))
      place(top+left,dy:.8cm,polygon(fill:cmyk(0%,0%,0%,50%),stroke:none,(0cm,1.3cm),(3cm,1.1cm),(6cm,1.6cm),(9cm,2.4cm),(12cm,2.8cm),(15cm,2.55cm),(18cm,1.9cm),(21cm,0cm),(21cm,1.6cm),(18cm,2.9cm),(15cm,3.1cm),(12cm,3.0cm),(9cm,2.7cm),(6cm,2.2cm),(3cm,1.7cm),(0cm,2.4cm)))
      place(bottom+left,rect(width:21cm,height:1.6cm,fill:colour,stroke:none))
      place(top+right,dx:-.7cm,dy:8cm,rect(width:18cm,height:19.2cm,radius:1.5cm,stroke:(right:.6pt+colour,top:.6pt+colour,bottom:.6pt+colour,left:none),fill:none))
    })
    set text(font:latin-sans)
    align(center,uni-logo(w:2.7cm))
    v(1.3cm)
    cl([T.C.],size:16pt)
    cl([SÜLEYMAN DEMİREL ÜNİVERSİTESİ],size:16pt)
    cl([SOSYAL BİLİMLER ENSTİTÜSÜ],size:22pt)
    cl([#up(info("department")) ANABİLİM DALI],size:14pt)
    v(1.5cm)
    cl(up(meta.title),size:18pt,bold:true)
    v(1fr)
    cl(student,size:14pt,bold:true)
    cl(degree,bold:true)
    v(5cm)
    cl([Danışman],size:14pt)
    cl(private("advisor"),size:14pt)
    v(1.5cm)
    cl([ISPARTA #info("year")])
    v(.3cm)
  }
  fresh()
  align(center,uni-logo())
  v(1cm)
  cl([T.C.],bold:true)
  cl([SÜLEYMAN DEMİREL ÜNİVERSİTESİ],bold:true)
  cl([SOSYAL BİLİMLER ENSTİTÜSÜ],bold:true)
  cl([#up(info("department")) ANABİLİM DALI],bold:true)
  v(1.4cm)
  cl(up(meta.title),size:14pt,bold:true,lines:lead)
  v(1fr)
  cl([HAZIRLAYAN],bold:true)
  cl(student,bold:true)
  cl(private("student_id"),bold:true)
  v(14pt)
  cl(degree,bold:true)
  v(1fr)
  cl([DANIŞMAN],bold:true)
  cl(private("advisor"),bold:true)
  v(1fr)
  cl([ISPARTA#if info("year")!=""{[ – #info("year")]}],bold:true)
  fresh()
  counter(page).update(2)
  set page(numbering:"i",number-align:center+bottom)
  let title(t,outlined:true)={
    set heading(numbering:none)
    show heading:set text(size:14pt,weight:"bold")
    show heading:set block(above:0pt,below:18pt+lead,sticky:true)
    align(center,heading(level:1,outlined:outlined,t))
  }
  header()
  title(if doctor{[DOKTORA TEZ SAVUNMA SINAV TUTANAĞI]}else{[YÜKSEK LİSANS TEZ SAVUNMA SINAV TUTANAĞI]})
  if named{
    if has("approval"){s("approval")}else{
      set text(size:10pt)
      set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:false)
      table(columns:(auto,1fr),align:left+top,inset:4pt,stroke:.5pt,
        [Adı Soyadı],student,[Anabilim Dalı],info("department"),[Tez Başlığı],meta.title,[Yeni Tez Başlığı],private("new_title"))
      v(8pt)
      [Süleyman Demirel Üniversitesi Lisansüstü Eğitim ve Öğretim Yönetmeliği hükümleri uyarınca yapılan tez savunma sınavında jürimiz #private("defense_date") tarihinde toplanmış ve yukarıda adı geçen öğrencinin tezi için;]
      v(8pt)
      cl([#mark(private("jury_vote")=="unanimous") OY BİRLİĞİ #h(18pt)#mark(private("jury_vote")=="majority") OY ÇOKLUĞU],size:10pt,bold:true)
      [ile aşağıdaki kararı almıştır.]
      for (k,t) in (("accept","Yapılan savunma sınavı sonucunda aday başarılı bulunmuş ve tez KABUL edilmiştir."),("revise","Yapılan savunma sınavı sonucunda tezin DÜZELTİLMESİ kararlaştırılmıştır."),("reject","Yapılan savunma sınavı sonucunda aday başarısız bulunmuş ve tezinin REDDEDİLMESİ kararlaştırılmıştır."),("absent","Öğrenci tez savunma sınavına KATILMAMIŞTIR.")){
        parbreak()
        [#mark(private("jury_result")==k) #t]
      }
      v(8pt)
      let members=(private("advisor")+" | "+private("advisor_affiliation")+" | "+private("advisor_result"),)+private("committee").split("\n").filter(x=>x!="")
      table(columns:(auto,1fr,2.4cm,1.5cm),align:left+top,inset:4pt,stroke:.5pt,
        table.header(strong[TEZ SINAV JÜRİSİ],strong[Adı Soyadı/Üniversitesi],strong[Kabul/Ret],strong[İmza]),
        ..range(if doctor{5}else{3}).map(i=>{
          let v=members.at(i,default:"").split(" | ")
          let r=v.at(2,default:"")
          (if i==0{[Danışman]}else{[Jüri Üyesi]},block({v.at(0,default:"");linebreak();v.at(1,default:"")}),
            block({[#mark(r=="accept") Kabul];linebreak();[#mark(r=="revise") Düzeltme];linebreak();[#mark(r=="reject") Ret]}),[])
        }).flatten())
      v(10pt)
      [Tez başlığının değişmesi önerildiyse yeni başlık ilgili alana yazılır. Oy çokluğu, düzeltme veya ret kararlarında gerekçeli jüri raporu eklenir.]
    }
  }else{[Kimlik bilgileri kör değerlendirme nüshasında çıkarılmıştır.]}
  fresh()
  header()
  v(1cm)
  title([YEMİN METNİ])
  if named{
    if has("ethics"){s("ethics")}else{
      [#degree olarak sunduğum “#meta.title” adlı çalışmanın, tezin proje safhasından sonuçlanmasına kadar ki bütün süreçlerde bilimsel ahlak ve geleneklere aykırı düşecek bir yardıma başvurulmaksızın yazıldığını ve yararlandığım eserlerin Bibliyografya’da gösterilenlerden oluştuğunu, bunlara atıf yapılarak yararlanılmış olduğunu belirtir ve onurumla beyan ederim.]
    }
    v(2cm)
    align(right,block({set par(first-line-indent:0pt,justify:false);[İmza];linebreak();student;linebreak();private("oath_date")}))
  }else{[Kimlik bilgileri kör değerlendirme nüshasında çıkarılmıştır.]}
  if named and has("originality"){fresh();title([TEZ ÇALIŞMASI ORJİNALLİK RAPORU BEYAN BELGESİ]);s("originality")}
  if named and has("dedication"){fresh();align(center+horizon,s("dedication"))}
  if named and has("acknowledgements"){fresh();title([TEŞEKKÜR]);s("acknowledgements")}
  let summary(en:false)={
    set par(first-line-indent:(amount:1.25cm,all:true),leading:single,spacing:single,justify:true)
    block(width:100%,{
      set par(first-line-indent:0pt,leading:5.25pt,justify:false)
      strong([#(student,if en and info("title_en")!=""{info("title_en")}else{meta.title},if en{degree-en}else{degree},"Isparta",info("year")).filter(x=>x not in (none,"",[],[ ])).join([, ]).])
    })
    v(12pt)
    title(if en{[ABSTRACT]}else{[ÖZET]})
    s(if en{"abstract-en"}else{"abstract"})
    v(12pt)
    let words=if en{meta.keywords_en_list}else{meta.keywords_list}
    if words.len()>0{set par(first-line-indent:0pt,justify:false);[#strong(if en{[Key Words:]}else{[Anahtar Sözcükler:]}) #words.join(", ")]}
  }
  if s("abstract") not in (none,[],[ ]) or meta.keywords_list.len()>0 {
    fresh()
    summary()
  }
  if s("abstract-en") not in (none,[],[ ]) or meta.keywords_en_list.len()>0 {
    fresh()
    {set text(lang:"en");summary(en:true)}
  }
  if named and (has("preface") or private("funding")!=""){
    fresh()
    title([ÖNSÖZ])
    s("preface")
    if private("funding")!=""{parbreak();private("funding")}
  }
  fresh()
  let special(c)=up(as-text(c)) in ("GİRİŞ","INTRODUCTİON","SONUÇ","SONUÇLAR","CONCLUSİON")
  title([İÇİNDEKİLER])
  {
    set par(first-line-indent:0pt,leading:5.25pt,spacing:13.25pt,justify:false)
    align(right,[Sayfa])
    show outline.entry:e=>link(e.element.location(),block(width:100%,above:0pt,below:13.25pt,inset:(left:if e.level<=2{0pt}else{(e.level - 2)*5mm}),{
      let k=e.element
      let ch=k.numbering!=none and e.level==1 and not special(k.body)
      if ch{
        let n=counter(heading).at(k.location()).first()
        cl([#n. BÖLÜM],bold:true)
        cl(up(as-text(k.body)),bold:true)
      }else{
        [#if k.numbering!=none and e.level>1 and counter(heading).at(k.location()).first()>0{e.prefix()} #if e.level==1{strong(up(as-text(k.body)))}else{k.body} #box(width:1fr,repeat[.]) #e.page()]
      }
    }))
    outline(title:none,depth:5)
  }
  context{
    for (t,k) in (([TABLOLAR DİZİNİ],table),([ŞEKİLLER DİZİNİ],image)){
      if query(figure.where(kind:k,outlined:true)).len()>0{
        fresh()
        title(t)
        set par(first-line-indent:0pt,leading:5.25pt,spacing:13.25pt,justify:false)
        outline(title:none,target:figure.where(kind:k))
      }
    }
  }
  if has("symbols") or has("abbreviations"){
    fresh()
    title([KISALTMALAR DİZİNİ])
    set par(first-line-indent:0pt,leading:single,spacing:single)
    s("symbols")
    if has("abbreviations") and has("symbols"){parbreak()}
    s("abbreviations")
  }
  fresh()
  counter(page).update(1)
  set page(numbering:"1",number-align:center+bottom)
  counter(heading).update(0)
  set heading(numbering:(..ns)=>{
    let nums=ns.pos()
    if nums.len()==1{str(nums.first())}else{numbering("1.1.",..nums.slice(1))}
  })
  set figure(numbering:"1",gap:8pt)
  show figure.where(kind:table):set figure(supplement:[Tablo])
  show figure.where(kind:image):set figure(supplement:[Şekil])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:c=>block(width:100%,above:if c.kind==table{12pt}else{8pt},below:if c.kind==table{8pt}else{12pt},sticky:c.kind==table,{
    set text(size:12pt)
    set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
    let cap=[#strong[#c.supplement #c.counter.display(c.numbering).] #c.body]
    context {
      if c.kind!=table and measure(cap,width:145mm).width < 145mm{align(center,cap)}else{
        set par(hanging-indent:1.25cm,justify:true)
        align(left,cap)
      }
    }
  })
  set table(align:left+top,inset:4pt,stroke:.5pt)
  show table.cell:set text(size:11pt)
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  set math.equation(numbering:"(1)",supplement:[Denklem])
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:single,spacing:single)
  show quote.where(block:true):q=>block(inset:(left:1.25cm,right:.5cm),above:6pt,below:6pt,{
    set text(size:10pt)
    set par(first-line-indent:0pt,leading:single,spacing:single,justify:true)
    q.body
  })
  {
    show heading:h=>{
      if h.level==1{
        fresh()
        if up(as-text(h.body)) in ("GİRİŞ","INTRODUCTİON"){counter(heading).update(0)}
        block(width:100%,above:0pt,below:18pt+lead,sticky:true,{
          if not special(h.body){
            cl([#counter(heading).at(h.location()).first(). BÖLÜM],size:14pt,bold:true,lines:lead)
            v(18pt)
          }
          cl(up(as-text(h.body)),size:14pt,bold:true,lines:lead)
        })
      }else{
        block(width:100%,above:20pt+lead,below:6pt+lead,sticky:true,{
          set par(first-line-indent:0pt,justify:true,leading:lead)
          [#box(width:1.25cm)#strong([#if counter(heading).at(h.location()).first()>0{numbering(h.numbering,..counter(heading).at(h.location()))} #h.body])]
        })
      }
    }
    s("body")
  }
  if has("bibliography") or has("bib_manual"){
    fresh()
    title([KAYNAKÇA])
    set par(first-line-indent:0pt,leading:single,spacing:single,justify:true)
    if has("bibliography"){render-bib(s("bibliography"),size:12pt,leading:single,entry-spacing:6pt,hanging-indent:1.25cm)}else{s("bib_manual")}
  }
  if has("appendix"){
    fresh()
    title([EKLER])
    counter(heading).update(0)
    set heading(numbering:"Ek. 1",outlined:false)
    show heading.where(level:1):h=>{
      let n=counter(heading).at(h.location()).first()
      if n>1{fresh()}
      block(width:100%,above:0pt,below:lead,sticky:true,strong([Ek. #n #h.body]))
    }
    s("appendix")
  }
  if named and (has("cv") or has("vita")){
    fresh()
    title([ÖZGEÇMİŞ])
    if has("cv"){s("cv")}
    if has("vita") and s("vita")!=s("cv"){
      if has("cv"){parbreak()}
      s("vita")
    }
    if private("publication_count")!=""{parbreak();strong[Bilimsel Yayınlar ve Çalışmalar];parbreak();private("publication_count")}
  }
}

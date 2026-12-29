#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let value(k)=meta.at(k,default:"")
  let info(k)=if value(k)==none{""}else{str(value(k))}
  let named=not meta.is_blind
  let phd=info("degree_type")=="doctor"
  let degree=if phd{[Doktora Tezi]}else{[Yüksek Lisans Tezi]}
  let degree-en=if phd{[PhD. Thesis]}else{[Master Thesis]}
  let up(x)=upper(x.replace("i","İ").replace("ı","I"))
  let name(n)={
    let a=n.split(" ")
    if a.len()>1{a.slice(0,-1).join(" ")+" "+upper(a.last())}else{n}
  }
  let student=if named{meta.authors.map(a=>name(a.name)).join(", ")}else{""}
  let private(k)=if named{info(k)}else{""}
  let fresh()=pagebreak(weak:true)
  let lead=8.7pt
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,lang:"tr",region:"TR",size:12pt,fill:black,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:lead,spacing:lead,first-line-indent:(amount:1cm,all:true))
  set page(paper:"a4",margin:(left:3cm,right:2.5cm,top:3cm,bottom:2.5cm),numbering:none)
  show link:set text(fill:black)
  let center-line(c,bold:false)=block(width:100%,above:0pt,below:0pt,{
    set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
    align(center,text(weight:if bold{"bold"}else{"regular"},c))
  })
  let school()={
    center-line([KARADENİZ TEKNİK ÜNİVERSİTESİ],bold:true)
    center-line([FEN BİLİMLERİ ENSTİTÜSÜ],bold:true)
  }
  let title()=center-line(up(meta.title),bold:true)
  let department()=center-line([#up(info("department")) ANABİLİM DALI],bold:true)
  v(1cm)
  school()
  v(3cm)
  department()
  v(2cm)
  title()
  v(1fr)
  center-line(if phd{[DOKTORA TEZİ]}else{[YÜKSEK LİSANS TEZİ]},bold:true)
  v(2cm)
  center-line(student,bold:true)
  v(2cm)
  center-line([#up(info("month")) #info("year")],bold:true)
  center-line([TRABZON],bold:true)
  v(1cm)
  fresh()
  // Supply a legally authorised university image with descriptive alt text in slot:logo.
  if has("logo"){
    place(top+center,dy:-2cm,block(width:50mm,height:30mm,align(center+horizon,{
      show image:set image(width:30mm,alt:"Karadeniz Teknik Üniversitesi")
      set figure(numbering:none,outlined:false)
      show figure:f=>f.body
      s("logo")
    })))
  }
  v(1cm)
  school()
  v(2cm)
  department()
  v(2cm)
  title()
  v(1fr)
  center-line(student)
  center-line([ORCID : #private("orcid")])
  v(1.4cm)
  center-line([Karadeniz Teknik Üniversitesi Fen Bilimleri Enstitüsünce])
  center-line(["#if phd{[DOKTOR]}else{[YÜKSEK LİSANS]}#if info("department")!=""{[ (#up(info("department")))]}"])
  center-line([Unvanı Verilmesi İçin Kabul Edilen Tezdir.])
  v(1.1cm)
  align(center,block(width:13cm,{
    set par(first-line-indent:0pt,justify:false)
    grid(columns:(auto,auto,1fr),column-gutter:6pt,row-gutter:lead,align:left+top,
      [Tezin Enstitüye Verildiği Tarih],[:],private("submission_date"),
      [Tezin Savunma Tarihi],[:],private("defense_date"))
    v(1cm)
    grid(columns:(auto,auto,1fr),column-gutter:6pt,row-gutter:lead,align:left+top,
      [Tez Danışmanı],[:],private("advisor"),
      [ORCID],[:],private("advisor_orcid"))
  }))
  v(1fr)
  center-line([Trabzon #info("year")])
  fresh()
  v(1cm)
  school()
  v(1cm)
  center-line([#info("department") Anabilim Dalında])
  center-line([#student Tarafından Hazırlanan])
  v(1cm)
  title()
  v(1.6cm)
  center-line([başlıklı bu çalışma, Enstitü Yönetim Kurulunun #private("decision") kararıyla oluşturulan jüri tarafından yapılan sınavda])
  center-line(if phd{[DOKTORA TEZİ]}else{[YÜKSEK LİSANS TEZİ]},bold:true)
  center-line([olarak kabul edilmiştir.])
  v(1fr)
  if named{
    set par(first-line-indent:0pt,justify:false)
    [Jüri Üyeleri]
    v(16pt)
    let members=(private("chair"),)+private("committee").split("\n").filter(x=>x!="")
    grid(columns:(auto,auto,1fr,4cm),column-gutter:4pt,row-gutter:18pt,align:left+top,
      ..range(if phd{5}else{3}).map(i=>(
        if i==0{[Başkan]}else{[Üye]},[:],members.at(i,default:""),repeat[.])).flatten())
  }
  v(1fr)
  center-line(private("director"))
  center-line([Enstitü Müdürü])
  fresh()
  counter(page).update(3)
  set page(numbering:"I",number-align:center+bottom)
  let front(t)={
    v(1cm)
    set heading(numbering:none)
    show heading:set block(above:0pt,below:20.7pt,sticky:true)
    align(center,heading(level:1,t))
  }
  front([ÖNSÖZ])
  if named and has("acknowledgements"){s("acknowledgements")}else if not named{[Önsöz, kör değerlendirme nüshasında çıkarılmıştır.]}
  if named{v(1fr);align(right,block({set par(first-line-indent:0pt);student;linebreak();[Trabzon #info("year")]}))}
  fresh()
  front([TEZ ETİK BEYANNAMESİ])
  if named{
    if has("ethics"){s("ethics")}else{[#degree olarak sunduğum “#meta.title” başlıklı bu çalışmada bilimsel araştırma ve etik kurallarına uygun olarak davrandığımı beyan ederim. #private("submission_date")]}
    v(1fr)
    align(right,student)
  }else{[Kimlik ve imza bilgileri kör değerlendirme nüshasında çıkarılmıştır.]}
  fresh()
  front([İÇİNDEKİLER])
  align(right,underline[Sayfa No])
  {
    set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
    outline(title:none,depth:5,indent:5mm)
  }
  let summary(en:false)={
    v(1cm)
    center-line(if en{degree-en}else{degree})
    {
      set heading(numbering:none)
      align(center,heading(level:1,if en{[SUMMARY]}else{[ÖZET]}))
    }
    v(20.7pt)
    center-line(if en{upper(info("title_en"))}else{up(meta.title)})
    v(10pt)
    center-line(student)
    v(10pt)
    center-line(if en{[Karadeniz Technical University]}else{[Karadeniz Teknik Üniversitesi]})
    center-line(if en{[The Graduate School of Natural and Applied Sciences]}else{[Fen Bilimleri Enstitüsü]})
    center-line(if en{[ #info("department_en") Graduate Program]}else{[#info("department") Anabilim Dalı]})
    center-line(if en{[Supervisor: #private("advisor_en")]}else{[Danışman: #private("advisor")]})
    center-line(if en{[#info("year"), #info("main_pages") Pages #if info("appendix_pages")!=""{[, #info("appendix_pages") Pages Appendix]}]}else{[#info("year"), #info("main_pages") Sayfa #if info("appendix_pages")!=""{[, #info("appendix_pages") Sayfa Ek]}]})
    v(20.7pt)
    s(if en{"abstract-en"}else{"abstract"})
    v(20.7pt)
    set par(first-line-indent:0pt,justify:false,leading:1.8pt)
    let words=if en{meta.keywords_en_list}else{meta.keywords_list}
    if words.len()>0{[#if en{[Key Words:]}else{[Anahtar Kelimeler:]} #words.join(", ")]}
  }
  fresh()
  summary()
  if has("abstract-en"){fresh();{set text(lang:"en");summary(en:true)}}
  context{
    for (label,kind) in (([ŞEKİLLER DİZİNİ],image),([TABLOLAR DİZİNİ],table)){
      if query(figure.where(kind:kind,outlined:true)).len()>0{
        fresh()
        front(label)
        align(right,underline[Sayfa No])
        set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
        outline(title:none,target:figure.where(kind:kind))
      }
    }
  }
  if has("symbols") or has("abbreviations"){
    fresh()
    front([SEMBOLLER VE KISALTMALAR DİZİNİ])
    set par(first-line-indent:0pt)
    s("symbols")
    if has("abbreviations") and has("symbols"){parbreak()}
    s("abbreviations")
  }
  fresh()
  counter(page).update(1)
  set page(numbering:"1",footer:none,header:context {
    let p=here().page()
    if not query(<ktu-chapter>).any(x=>x.location().page()==p){align(center,counter(page).display("1"))}
  })
  let chapter()={fresh();[ #metadata(none)<ktu-chapter> ];v(1cm)}
  let app=state("ktu-appendix",false)
  counter(heading).update(0)
  set heading(numbering:"1.1.")
  set figure(numbering:"1",gap:lead)
  show figure.where(kind:table):set figure(supplement:[Tablo])
  show figure.where(kind:image):set figure(supplement:[Şekil])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure:set block(above:20.7pt,below:20.7pt)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,{
    set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
    align(center,[#c.supplement #c.counter.display(c.numbering). #c.body])
  })
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  show figure.where(kind:table):f=>context {
    let t=f.body.fields().at("children",default:(f.body,)).first()
    let hd=t.fields().at("children",default:()).first(default:none)
    if f.caption==none or hd==none or hd.func()!=table.header or not oni-exceeds-page(t,share:.9){f}else{
      let n=t.columns.len()
      let w=if t.columns.all(x=>x==auto){155mm}else{measure(t,width:155mm).width}
      set table(stroke:(_,y)=>if y==0{(bottom:.5pt)})
      show table.cell:c=>context{
        let cont=c.y==0 and here().page()>f.location().page()
        let cap=if cont{block(width:w,above:0pt,below:0pt,{
          set par(first-line-indent:0pt,leading:1.8pt,justify:false)
          align(center,[#if app.at(f.location()){[Ek ]}Tablo #f.caption.counter.at(f.location()).first()'nin devamı])
        })}else{[]}
        let gap=if cont{measure(cap,width:w).height+6pt}else{0pt}
        block(width:if t.columns.all(x=>x==auto){w*c.colspan/n}else{auto},above:0pt,below:0pt,{
          if c.y==0 and c.x==0{
            if cont{place(top+left,pdf.artifact(cap))}
            place(top+left,dy:gap,line(length:w,stroke:.7pt))
          }
          if cont{v(gap,weak:false)}
          c
        })
      }
      f
    }
  }
  set math.equation(numbering:"(1)",supplement:[Denklem])
  show ref:r=>{
    if r.element!=none and r.element.func()==math.equation and r.element.numbering!=none{
      link(r.target,[Denklem #numbering(r.element.numbering,..counter(math.equation).at(r.element.location()))])
    }else{r}
  }
  show math.equation.where(block:true):set block(above:20.7pt,below:20.7pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  let as-text(c)=if c.has("text"){c.text}else if c.has("children"){c.children.map(as-text).join()}else{""}
  show heading:h=>{
    if h.level==1{chapter()}
    block(width:100%,above:if h.level==1{0pt}else{24pt},below:18pt,sticky:true,{
      set par(first-line-indent:0pt,justify:false,leading:1.8pt)
      let prefix=if h.numbering==none{[]}else{numbering(h.numbering,..counter(heading).at(h.location()))}
      strong([#prefix #if h.level==1{up(as-text(h.body))}else{h.body}])
    })
  }
  s("body")
  if has("bibliography") or has("bib_manual"){
    heading(level:1)[KAYNAKLAR]
    set par(first-line-indent:0pt,leading:1.8pt,spacing:12pt)
    if has("bibliography"){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:12pt,hanging-indent:1cm)}else{s("bib_manual")}
  }
  if has("appendix"){
    heading(level:1)[EKLER]
    app.update(true)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    show figure.where(kind:table):set figure(supplement:[Ek Tablo])
    show figure.where(kind:image):set figure(supplement:[Ek Şekil])
    set math.equation(numbering:"(E.1)",supplement:[Denklem])
    set heading(numbering:"Ek 1.")
    counter(heading).update(0)
    set par(first-line-indent:1cm,leading:1.8pt,spacing:1.8pt)
    show heading.where(level:1):h=>block(width:100%,above:18pt,below:18pt,sticky:true,[#strong[#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]])
    s("appendix")
  }
  if named and (has("cv") or has("vita")){
    chapter()
    set heading(numbering:none)
    show heading.where(level:1):h=>block(width:100%,above:0pt,below:18pt,sticky:true,align(left,strong(h.body)))
    heading(level:1)[ÖZGEÇMİŞ]
    if has("cv"){s("cv")}
    if has("vita") and s("vita")!=s("cv"){
      if has("cv"){parbreak()}
      s("vita")
    }
  }
}

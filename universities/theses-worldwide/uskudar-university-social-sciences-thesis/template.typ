#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let pv(k)=if named{g(k)}else{""}
  let author=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let doctor=g("degree")=="doctor"
  let deg=if doctor{[DOKTORA TEZİ]}else{[YÜKSEK LİSANS TEZİ]}
  let jury=pv("jury").split(";").map(str.trim).filter(has)
  let up(v)=upper(v.replace("i","İ").replace("ı","I"))
  let next()=pagebreak(weak:true)
  let lead=8.7pt
  let single=1.8pt
  let footer(n)=context align(center,text(size:12pt,counter(page).display(n)))
  let margin=(left:if doctor{40mm}else{35mm},right:25mm,y:25mm)
  set document(title:meta.title,author:if has(author){(author,)}else{()})
  show: oni-academic-defaults.with(quote-inset: (left:12.5mm,right:0pt),continued:(none,[(devam)],[(devam)]),repeat-caption:true)
  show figure:set align(left)
  show: oni-figures.with(layout:p=>{
    p.words
    p.captions
    align(center,p.body)
    if p.note!=none{block(width:100%,above:4pt,align(left,text(size:10pt,[#emph[Not.] #p.note])))}
    p.footnotes
  })
  set page(paper:"a4",margin:margin,numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"tr",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead+6pt,first-line-indent:(amount:1cm,all:true),justify:true)
  let cover(inner:false)={
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    set text(weight:"bold")
    align(center,{
      if not inner{image("assets/university-logo.png",width:29.6mm,alt:"Üsküdar Üniversitesi logosu");v(5mm)}
      [T.C. \ ÜSKÜDAR ÜNİVERSİTESİ SOSYAL BİLİMLER ENSTİTÜSÜ]
      v(8mm)
      if has(g("department")){[#up(g("department")) ANABİLİM DALI];parbreak()}
      if has(g("program")){[#up(g("program")) PROGRAMI];parbreak()}
      deg
      v(if inner{13mm}else{23mm})
      text(size:14pt,up(meta.title))
      v(14mm)
      author
      v(13mm)
      if has(pv("advisor")){[Tez Danışmanı];linebreak();pv("advisor")}
      if inner and has(pv("funding")){v(12mm);pv("funding")}
      v(1fr)
      if has(g("month_year")){[İSTANBUL-#g("month_year")]}else{[İSTANBUL]}
    })
  }
  let substantive=has(author) or has(pv("approval_pdf")) or ("body","abstract","abstract-en","appendix","bibliography","bib_manual","approval","declaration","preface","acknowledgements","symbols","abbreviations").any(k=>has(s(k)))
  if g("print_mode")=="print" and substantive{cover();pagebreak();pagebreak()}
  cover(inner:true)
  if substantive{next()}
  if named and has(pv("approval_pdf")){
    set page(margin:0pt)
    image(pv("approval_pdf"),width:100%,alt:"Tez onay belgesi")
    next()
    if has(s("approval")){
      set page(margin:margin)
      align(center,strong[TEZ ONAYI EK AÇIKLAMA])
      s("approval")
      next()
    }
  }else if named and (has(author) or has(pv("advisor")) or has(s("approval"))){
    set par(first-line-indent:0pt,spacing:4pt,leading:2pt,justify:false)
    set text(size:10pt)
    align(center,strong[T.C. \ ÜSKÜDAR ÜNİVERSİTESİ \ SOSYAL BİLİMLER ENSTİTÜSÜ])
    align(center,text(size:14pt,weight:"bold",if doctor{[DOKTORA TEZ SINAV TUTANAĞI]}else{[YÜKSEK LİSANS TEZ SINAV TUTANAĞI]}))
    v(9pt)
    strong[GENEL BİLGİLER]
    table(columns:(40mm,1fr),stroke:.4pt,inset:3pt,align:left+top,
      [Öğrenci No:],pv("student_id"),
      [Öğrenci Adı Soyadı:],author,
      [Anabilim Dalı:],g("department"),
      [Tez Danışmanı:],pv("advisor"),
      [Tezin Başlığı:],meta.title,
    )
    align(center,strong[TEZ SAVUNMA SINAVI TUTANAĞI])
    let checkbox=box(width:7pt,height:7pt,stroke:.6pt)
    block(width:100%,stroke:.4pt,inset:5pt,{
      grid(columns:(1fr,1fr),align:left,
        [Toplantı Tarihi: #pv("defense_date")],[Saati: #pv("defense_time")])
      [Öğrenci Savunmaya: #checkbox GELDİ]
      parbreak()
      [Üniversitemiz Lisansüstü Eğitim-Öğretim ve Sınav Yönetmeliğinin ilgili hükümleri uyarınca tez bilimsel olarak incelenmiş, adayın tez çalışmasını sunmasının ardından, adaya tez çalışması ile ilgili sorular yöneltilmiştir. Yapılan değerlendirmeler sonunda adayın tez çalışmasıyla ilgili aşağıdaki kararı,]
      parbreak()
      align(center,[#checkbox OY BİRLİĞİ #h(18mm) #checkbox OY ÇOKLUĞU])
      [#checkbox Yapılan savunma sınavında adayın başarılı bulunması sonucunda tez KABUL edilmiştir.]
      parbreak()
      [#checkbox Yapılan savunma sınavı sonucunda tezin DÜZELTİLMESİ için ek süre verilmesinin Enstitü Müdürlüğüne önerilmesi kararı alınmıştır (en fazla 3 ay).]
      parbreak()
      [#checkbox Yapılan savunma sınavının sonucunda tezin REDDEDİLMESİ kararı alınmıştır.]
      parbreak()
      [Savunmada Tezin Başlığı: #checkbox Değişmedi #checkbox Değişti]
      parbreak()
      [Tezin Yeni Başlığı: #pv("new_title")]
      parbreak()
      [Öğrenci Savunmaya: #checkbox GELMEDİ]
      parbreak()
      [Üniversitemiz Lisansüstü Eğitim-Öğretim ve Sınav Yönetmeliğinin ilgili hükümleri uyarınca jüri toplanmış, ancak öğrenci savunma sınavına gelmemiştir.]
      align(center,[#checkbox OY BİRLİĞİ İLE REDDEDİLMİŞTİR])
      if has(pv("decision")){parbreak();[Jüri Kararı: #pv("decision")]}
      if has(s("approval")){parbreak();s("approval")}
    })
    let members=(pv("advisor"),)+jury
    table(columns:(34mm,1fr,29mm),stroke:.4pt,inset:3pt,align:left+top,
      table.header([Tez Sınavı Jürisi],[Unvanı, Adı Soyadı],[İmza]),
      ..members.enumerate().map(((i,n))=>(if i==0{[Danışman Üye]}else{[Üye]},n,block(height:10mm))).flatten())
    if has(pv("director")){v(7mm);align(right,[#pv("director") \ Enstitü Müdürü])}
    next()
  }
  counter(page).update(1)
  set page(margin:margin,numbering:"i",footer:footer("i"),footer-descent:40%)
  let front(t,outlined:true)={
    show heading:set text(size:14pt,weight:"bold")
    show heading:set block(width:100%,sticky:true,above:0pt,below:24pt)
    heading(numbering:none,outlined:outlined,t)
  }
  if named and (has(author) or has(s("declaration"))){
    v(10mm)
    [Bu çalışmanın kendi tez çalışmam olduğunu, planlanmasından yazımına kadar hiçbir aşamasında etik dışı davranışımın olmadığını, tezdeki bütün bilgileri akademik ve etik kurallar içinde elde ettiğimi, tez çalışmasıyla elde edilmeyen bütün bilgi ve yorumlara kaynak gösterdiğimi beyan ederim.]
    if has(s("declaration")){parbreak();s("declaration")}
    v(24mm)
    align(right,[#pv("defense_date") \ #author \ İmza])
    next()
  }
  if named and (has(s("preface")) or has(s("acknowledgements")) or has(pv("funding"))){
    front([ÖNSÖZ ve/veya TEŞEKKÜR])
    s("preface")
    parbreak()
    s("acknowledgements")
    if has(pv("funding")){parbreak();pv("funding")}
    next()
  }
  let abstract(t,k,title,keys)=if has(s(k)) or keys.len()>0{
    if k=="abstract-en" and has(title){align(center,text(weight:"bold",upper(title)));v(13.8pt)}
    front(t)
    s(k)
    if keys.len()>0{
      parbreak()
      block(width:100%,above:20.7pt,[#strong(if k=="abstract"{[Anahtar Kelimeler:]}else{[Keywords:]}) #keys.join(", ")])
    }
    next()
  }
  abstract([ÖZET],"abstract",meta.title,meta.keywords_list)
  abstract([ABSTRACT],"abstract-en",g("title_en"),meta.keywords_en_list)
  if substantive{
    front([İÇİNDEKİLER],outlined:false)
    show outline.entry.where(level:1):set text(weight:"bold")
    show outline.entry.where(level:1):e=>if e.element.func()==heading and e.element.numbering!=none and e.element.supplement==[Ek]{
      context link(e.element.location(),block(width:100%,[Ek #counter(heading).at(e.element.location()).first(): #e.element.body #box(width:1fr,repeat[.]) #e.page()]))
    }else{e}
    outline(title:none,depth:3,indent:5mm)
    next()
  }
  context{
    for (t,k) in (([TABLOLAR DİZİNİ],table),([ŞEKİLLER DİZİNİ],image)){
      if query(figure.where(kind:k)).any(f=>f.caption!=none){
        front(t)
        outline(title:none,target:figure.where(kind:k))
        next()
      }
    }
  }
  if has(s("symbols")) or has(s("abbreviations")){
    front([SİMGELER VE KISALTMALAR DİZİNİ])
    s("symbols")
    parbreak()
    s("abbreviations")
    next()
  }
  counter(page).update(1)
  set page(numbering:"1",footer:footer("1"))
  counter(heading).update(0)
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:lead+12pt,below:lead+6pt)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):set block(above:0pt,below:24pt+lead)
  show heading.where(level:1):h=>{
    next()
    if h.numbering!=none{show regex("[iı]"):t=>up(t.text);show text:upper;h}else{h}
  }
  show quote.where(block:true):set block(above:lead+6pt,below:lead+6pt)
  show quote.where(block:true):set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set figure(gap:5pt,placement:none)
  set figure.caption(position:top,separator:[ ])
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  show figure.caption:set block(width:100%,above:5pt,below:4pt)
  show figure.caption:set align(left)
  show figure.caption:c=>context block(width:100%,sticky:c.kind==table,align(left,{
    if c.numbering!=none{strong([#c.supplement #c.counter.display(c.numbering)]);linebreak()}
    emph(c.body)
  }))
  set table(align:left+top,inset:4pt)
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  s("body")
  if has(s("bibliography")) or has(s("bib_manual")){
    next()
    show heading.where(level:1):set align(center)
    heading(numbering:none)[KAYNAKLAR]
    set text(size:10pt)
    set par(first-line-indent:0pt,hanging-indent:12.5mm,leading:1.5pt,spacing:7.5pt)
    if has(s("bibliography")){
      render-bib(s("bibliography"),size:10pt,hanging-indent:12.5mm,leading:1.5pt,entry-spacing:7.5pt)
    }else{s("bib_manual")}
  }
  if has(s("appendix")){
    next()
    counter(heading).update(0)
    set heading(numbering:"1.1",supplement:[Ek])
    show heading.where(level:1):h=>{
      next()
      block(width:100%,sticky:true,above:0pt,below:24pt+lead,strong([Ek #context counter(heading).display(h.numbering): #h.body]))
    }
    s("appendix")
  }
}

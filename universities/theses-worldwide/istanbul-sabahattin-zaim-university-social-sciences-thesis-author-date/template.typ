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
  let gap=lead+12pt
  let footer(n)=context align(center,text(size:12pt,counter(page).display(n)))
  let ord=("BİRİNCİ","İKİNCİ","ÜÇÜNCÜ","DÖRDÜNCÜ","BEŞİNCİ","ALTINCI","YEDİNCİ","SEKİZİNCİ","DOKUZUNCU","ONUNCU")
  let chapter(n)=ord.at(n - 1,default:str(n))+ " BÖLÜM"
  let margin=(left:40mm,right:25mm,y:25mm)
  set document(title:meta.title,author:if has(author){(author,)}else{()})
  show: oni-academic-defaults
  show: oni-figures
  set page(paper:"a4",margin:margin,numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"tr",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:gap,first-line-indent:0pt,justify:true)
  let cover(inner:false)={
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
    set text(size:if inner{12pt}else{14pt},weight:"bold")
    align(center,{
      text(size:14pt,[T.C. \ İSTANBUL SABAHATTİN ZAİM ÜNİVERSİTESİ \ LİSANSÜSTÜ EĞİTİM ENSTİTÜSÜ])
      if has(g("department")){linebreak();text(size:14pt,[#up(g("department")) ANABİLİM DALI])}
      if has(g("program")){linebreak();text(size:14pt,[#up(g("program")) BİLİM DALI])}
      v(if inner{35mm}else{44mm})
      text(size:if inner{14pt}else{16pt},up(meta.title))
      v(if inner{23mm}else{30mm})
      deg
      v(if inner{18mm}else{27mm})
      author
      if inner and has(pv("advisor")){v(17mm);[Tez Danışmanı];linebreak();pv("advisor")}
      v(1fr)
      [İstanbul]
      if has(g("month_year")){linebreak();g("month_year")}
    })
  }
  let substantive=has(author) or ("body","abstract","abstract-en","appendix","bibliography","bib_manual","approval","declaration","preface","acknowledgements","symbols","abbreviations","cv").any(k=>has(s(k)))
  if g("print_mode")=="print" and substantive{cover();next()}
  cover(inner:true)
  if substantive{next()}
  counter(page).update(1)
  set page(numbering:"i",footer:footer("i"))
  let front(t,outlined:true)={
    show heading:set text(size:14pt,weight:"bold")
    show heading:set block(width:100%,sticky:true,above:0pt,below:20.7pt)
    show heading.where(level:1):h=>align(center,h.body)
    heading(numbering:none,outlined:outlined,t)
  }
  if named and (has(author) or has(pv("advisor")) or has(s("approval"))){
    // The sample uses three signatures for master's and five for doctorate.
    heading(numbering:none,outlined:true)[TEZ ONAYI]
    [Lisansüstü Eğitim Enstitüsü Müdürlüğüne,]
    parbreak()
    [Bu çalışma, jürimiz tarafından #g("department") Anabilim Dalı, #g("program") Bilim Dalında #deg olarak kabul edilmiştir.]
    parbreak()
    if has(pv("defense_date")){[Savunma Tarihi: #pv("defense_date")];parbreak()}
    if has(pv("decision")){[Karar: #pv("decision")];parbreak()}
    s("approval")
    let sig(n,role)=if has(n){
      grid(columns:(28mm,1fr,31mm),column-gutter:2mm,align:(left+top,left+top,right+bottom),
        role,n,block(height:12mm,align(bottom,[(Islak İmza) \ #line(length:29mm)])))
    }
    sig(pv("advisor"),[Danışman])
    for j in jury{sig(j,[Üye])}
    v(9mm)
    strong[Onay]
    parbreak()
    [Yukarıdaki imzaların, adı geçen öğretim üyelerine ait olduğunu onaylarım.]
    if has(pv("director")){v(11mm);align(right,[(Islak İmza) \ #pv("director") \ Enstitü Müdürü])}
    next()
  }
  if named and (has(author) or has(s("declaration"))){
    front([BİLİMSEL ETİK BİLDİRİMİ])
    [#deg olarak hazırladığım “#meta.title” adlı çalışmanın öneri aşamasından sonuçlandığı aşamaya kadar geçen süreçte bilimsel etiğe ve akademik kurallara özenle uyduğumu, tez içindeki tüm bilgileri bilimsel ahlak ve gelenek çerçevesinde elde ettiğimi, tez yazım kurallarına uygun olarak hazırladığımı, bu çalışmamda doğrudan veya dolaylı olarak yaptığım her alıntıya kaynak gösterdiğimi ve yararlandığım eserlerin kaynakçada gösterilenlerden oluştuğunu beyan ederim.]
    if has(s("declaration")){parbreak();s("declaration")}
    v(18mm)
    align(right,[Islak İmza \ #author])
    next()
  }
  if named and (has(s("preface")) or has(s("acknowledgements")) or has(pv("funding"))){
    front([ÖN SÖZ])
    s("preface")
    parbreak()
    s("acknowledgements")
    if has(pv("funding")){parbreak();pv("funding")}
    align(right,[#author \ İstanbul-#g("month_year")])
    next()
  }
  let abstract(t,k,title,keys)=if has(s(k)) or keys.len()>0{
    front(t)
    block(width:100%,{
      set text(size:14pt)
      set par(leading:9pt,spacing:9pt,justify:false)
      align(center,{
        if has(title){strong(if k=="abstract"{up(title)}else{upper(title)});linebreak()}
        if has(author){author;linebreak()}
        if k=="abstract"{if doctor{[Doktora]}else{[Yüksek Lisans]}}else{if doctor{[Ph.D.]}else{[Master]}}
        if has(g("program")){[, #g("program")]}
        if has(pv("advisor")){linebreak();if k=="abstract"{[Tez Danışmanı: ]}else{[Thesis Advisor: ]};pv("advisor")}
        if has(g("month_year")){linebreak();g("month_year")}
        if has(g("page_count")){[ – #g("page_count") #if k=="abstract"{[Sayfa]}else{[Pages]}]}
      })
    })
    v(12pt)
    s(k)
    if keys.len()>0{parbreak();block(width:100%,above:gap,[#strong(if k=="abstract"{[Anahtar Kelimeler:]}else{[Keywords:]}) #keys.join(", ")])}
    next()
  }
  abstract([ÖZET],"abstract",meta.title,meta.keywords_list)
  abstract([ABSTRACT],"abstract-en",g("title_en"),meta.keywords_en_list)
  if substantive{
    front([İÇİNDEKİLER],outlined:false)
    show outline.entry.where(level:1):set text(weight:"bold")
    show outline.entry.where(level:1):e=>if e.element.func()==heading and e.element.numbering!=none{
      context {
        let n=counter(heading).at(e.element.location()).first()
        if e.element.supplement==[Ek]{
          link(e.element.location(),block(width:100%,[EK #n #e.element.body #box(width:1fr,repeat[.]) #e.page()]))
        }else{
          link(e.element.location(),block(width:100%,above:12pt,below:3pt,{
            chapter(n)
            linebreak()
            [#upper(e.element.body) #box(width:1fr,repeat[.]) #e.page()]
          }))
        }
      }
    }else{e}
    outline(title:none,depth:4,indent:level=>calc.max(0,level - 2)*6mm)
    next()
  }
  context{
    for (t,k) in (([TABLOLAR LİSTESİ],table),([ŞEKİLLER LİSTESİ],image)){
      if query(figure.where(kind:k)).any(f=>f.caption!=none){front(t);outline(title:none,target:figure.where(kind:k));next()}
    }
  }
  if has(s("symbols")) or has(s("abbreviations")){
    front([KISALTMALAR])
    s("symbols")
    parbreak()
    s("abbreviations")
    next()
  }
  counter(page).update(1)
  set page(numbering:"1",footer:footer("1"))
  counter(heading).update(0)
  set heading(supplement:[Bölüm],numbering:(..ns)=>{
    let a=ns.pos()
    if a.len()==1{chapter(a.first())}
    else if a.len()>4{numbering("a)",a.last())}
    else{numbering("1.1.",..a)}
  })
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:gap,below:lead)
  show heading:set par(first-line-indent:0pt,leading:lead)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):h=>{
    next()
    if h.numbering!=none{
      for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)){c.update(0)}
      v(41.4pt)
      align(center,block(width:100%,sticky:true,below:20.7pt,{
        context counter(heading).display(h.numbering)
        linebreak()
        show regex("[iı]"):t=>up(t.text)
        show text:upper
        h.body
      }))
    }else{align(center,h.body)}
  }
  show heading.where(level:5):set text(style:"italic")
  show quote.where(block:true):set text(style:"italic")
  show quote.where(block:true):set block(inset:(left:15mm,right:0pt),above:gap,below:gap)
  set figure(numbering:n=>numbering("1.1",calc.max(1,counter(heading).get().first()),n),gap:15pt,placement:none)
  set figure.caption(separator:[: ])
  show figure.caption:set block(width:100%,above:6pt,below:6pt)
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  set math.equation(numbering:n=>[(#numbering("1.1",calc.max(1,counter(heading).get().first()),n))])
  show footnote.entry:set text(size:11pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:11pt*0.725,spacing:11pt*0.725+12pt)
  s("body")
  if has(s("bibliography")) or has(s("bib_manual")){
    next()
    heading(numbering:none)[KAYNAKÇA]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,hanging-indent:1cm,leading:1.8pt,entry-spacing:8.7pt)}
    else{s("bib_manual")}
  }
  if has(s("appendix")){
    next()
    counter(heading).update(0)
    set heading(numbering:"1.1",supplement:[Ek])
    set figure(numbering:n=>numbering("A1",calc.max(1,counter(heading).get().first()),n))
    set math.equation(numbering:n=>[(#numbering("A1",calc.max(1,counter(heading).get().first()),n))])
    show heading.where(level:1):h=>{
      next()
      for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)){c.update(0)}
      block(width:100%,sticky:true,below:20.7pt,strong([EK #context counter(heading).display(h.numbering) #h.body]))
    }
    s("appendix")
  }
  if named and has(s("cv")){next();front([ÖZGEÇMİŞ]);s("cv")}
}

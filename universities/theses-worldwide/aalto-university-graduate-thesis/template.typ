#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let val(k)={
    let x=meta.at(k,default:"")
    if x==none {""} else {x}
  }
  let lang=if val("lang_code") in ("fi","sv","en") {val("lang_code")} else {"en"}
  let tr(a,b,c,l:lang)=if l=="fi" {a} else if l=="sv" {b} else {c}
  let bachelor=val("degree")=="bachelor"
  let technology=val("degree")=="master-tech"
  let degree(l:lang)=if bachelor {tr([Kandidaatintyö],[Kandidatarbete],[Bachelor’s thesis],l:l)} else if technology {tr([Diplomityö],[Diplomarbete],[Master’s thesis],l:l)} else {tr([Maisterintutkielma],[Magisteravhandling],[Master’s thesis],l:l)}
  let university(l:lang)=tr([Aalto-yliopisto],[Aalto-universitetet],[Aalto University],l:l)
  let named=not meta.is_blind
  let authors=if named {meta.authors.map(a=>a.name).filter(a=>a not in (none,""))} else {()}
  let title=meta.title
  let work=("abstract","abstract-en","abstract-fi","abstract-sv","ai-disclosure","acknowledgements","abbreviations","body","bibliography","appendix").any(has)
  show:oni-academic-defaults
  show:oni-figures.with(layout:p=>{
    if p.above {p.words;p.captions;v(4pt);p.body} else {p.body;p.captions}
    if p.note!=none {block(above:.4em,align(left,text(size:11pt,p.note)))}
    p.footnotes
  })
  set document(title:if title in (none,[],"") {degree()} else {title},author:authors)
  set page(paper:"a4",margin:20mm,numbering:none)
  set text(font:("Georgia",)+latin-serif,size:12pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:2.7pt,spacing:8pt,first-line-indent:0pt)
  let mark(l:lang)={
    show figure:set figure(numbering:none,outlined:false)
    show figure:set block(above:0pt,below:0pt)
    show figure.caption:_=>none
    if has("cover-logo") {block(width:46mm,s("cover-logo"))}
    else {text(font:("Arial",)+latin-sans,size:14pt,weight:"bold",university(l:l))}
  }
  {
    set text(font:("Arial",)+latin-sans,size:12pt)
    set par(justify:false,leading:4pt,spacing:8pt)
    mark()
    v(27mm)
    if val("school")!="" {block(text(weight:"bold",val("school")))}
    if val("programme")!="" {block(text(weight:"bold",val("programme")))}
    v(8mm)
    block(text(size:26pt,title))
    if val("subtitle")!="" {v(8mm);block(text(size:14pt,val("subtitle")))}
    v(6mm)
    line(length:100%,stroke:1pt)
    v(6mm)
    if authors.len()>0 {block(text(weight:"bold",authors.join(", ")))}
    v(1fr)
    align(right,{
      set text(size:11pt)
      set par(spacing:2pt)
      block(text(weight:"bold",degree()))
      if val("degree_name")!="" {block([#val("degree_name")])}
      if val("year")!="" {block([#val("year")])}
    })
  }
  if work {
    pagebreak(weak:true)
    if val("copyright")=="yes" and authors.len()>0 {
      v(30mm)
      [Copyright © #val("year") #authors.join(", ")]
      pagebreak(weak:true)
    }
    set page(margin:(left:34mm,right:34mm,top:14mm,bottom:25mm),numbering:none)
    let abstract-page(k,l,main:false)=if has(k) {
      set text(lang:l,size:11pt)
      set par(justify:true,leading:2.5pt,spacing:5pt,first-line-indent:0pt)
      let label(x)=text(font:("Arial",)+latin-sans,weight:"bold",size:11pt,x)
      let row(a,b)={
        block(width:100%,above:0pt,below:0pt,{
          set par(justify:false,leading:2.5pt,spacing:0pt)
          line(length:100%,stroke:.35pt)
          v(1.5pt)
          [#label(a) #h(4pt) #b]
          v(5pt)
        })
      }
      move(dx:-14mm,mark(l:l))
      v(20mm)
      if authors.len()>0 {row(tr([Tekijä],[Författare],[Author],l:l),authors.join(", "))}
      let translated=val("title_"+l)
      let atitle=if main or translated=="" {title} else {translated}
      row(tr([Työn nimi],[Titel],[Title of thesis],l:l),atitle)
      if val("degree_name")!="" {row(tr([Tutkinto],[Examen],[Degree],l:l),val("degree_name"))}
      if val("programme")!="" {row(tr([Koulutusohjelma],[Utbildningsprogram],[Degree programme],l:l),val("programme"))}
      if val("major")!="" or val("major_code")!="" {
        block(width:100%,above:0pt,below:0pt,{
          set par(justify:false,leading:2.5pt,spacing:0pt)
          line(length:100%,stroke:.35pt)
          v(1.5pt)
          grid(columns:(1fr,auto),column-gutter:5pt,align:left+top,
            [#label(tr([Pääaine],[Huvudämne],[Major],l:l)) #val("major")],
            if val("major_code")!="" {[#label(tr([Pääaineen koodi],[Huvudämnets kod],[Code of major],l:l)) #val("major_code")]} else {[]})
          v(5pt)
        })
      }
      if named and val("supervisor")!="" {row(if bachelor {tr([Vastuuopettaja],[Ansvarslärare],[Responsible teacher],l:l)} else {tr([Työn valvoja],[Övervakare],[Supervisor],l:l)},val("supervisor"))}
      if named and val("advisor")!="" {row(tr([Työn ohjaaja],[Handledare],[Advisor],l:l),val("advisor"))}
      if val("partner")!="" {row(tr([Yhteistyökumppani],[Samarbetspartner],[Collaborative partner],l:l),val("partner"))}
      block(width:100%,above:0pt,below:0pt,{
        line(length:100%,stroke:.35pt)
        v(1.5pt)
        grid(columns:(1fr,1fr,1fr),column-gutter:6pt,align:left+top,
          [#label(tr([Päivämäärä],[Datum],[Date],l:l)) #val("date")],
          [#label(tr([Sivumäärä],[Sidantal],[Number of pages],l:l)) #(if val("page_count") not in (none,"") {val("page_count")} else {context counter(page).final().first()})],
          [#label(tr([Kieli],[Språk],[Language],l:l)) #(if lang=="fi" {tr([suomi],[finska],[Finnish],l:l)} else if lang=="sv" {tr([ruotsi],[svenska],[Swedish],l:l)} else {tr([englanti],[engelska],[English],l:l)})])
        v(1.5pt)
        line(length:100%,stroke:.35pt)
      })
      block(above:8pt,label(tr([Tiivistelmä],[Sammandrag],[Abstract],l:l)))
      s(k)
      if main and k=="abstract" and has("abstract-"+lang) {s("abstract-"+lang)}
      let keys=if main {meta.keywords} else {val("keys_"+l)}
      if keys not in (none,"",[],[ ]) {
        v(5pt)
        row(tr([Avainsanat],[Nyckelord],[Keywords],l:l),keys)
        line(length:100%,stroke:.35pt)
      }
      pagebreak(weak:true)
    }
    abstract-page("abstract",lang,main:true)
    for l in ("en","fi","sv") {
      if l!=lang {abstract-page("abstract-"+l,l)}
      else if not has("abstract") {abstract-page("abstract-"+l,l,main:true)}
    }
    set page(margin:(left:34mm,right:34mm,top:35mm,bottom:25mm),numbering:"1",footer:context align(center,counter(page).display()))
    set heading(numbering:"1.1",supplement:tr([Luku],[Kapitel],[Chapter]))
    show heading:set text(font:("Arial",)+latin-sans,weight:"bold")
    show heading:set par(justify:false,first-line-indent:0pt)
    show heading:set block(above:14.7pt,below:14.7pt,sticky:true)
    show heading.where(level:1):set text(size:16pt)
    show heading.where(level:2):set text(size:14pt)
    show heading.where(level:3):set text(size:12pt)
    let front(k,label)=if has(k) {
      heading(level:1,numbering:none,label)
      s(k)
      pagebreak(weak:true)
    }
    context if has("body") and query(heading.where(outlined:true)).len()>0 {
      heading(level:1,numbering:none,outlined:false,tr([Sisällys],[Innehållsförteckning],[Table of contents]))
      outline(title:none,depth:4,indent:12pt)
      pagebreak(weak:true)
    }
    if named {front("acknowledgements",tr([Esipuhe ja kiitokset],[Förord och tack],[Preface and acknowledgements]))}
    front("ai-disclosure",tr([Tekoälyn käytön kuvaus],[Redogörelse för användning av AI],[Statement on the use of artificial intelligence]))
    front("abbreviations",tr([Lyhenteet],[Förkortningar],[Abbreviations]))
    set figure(gap:5pt)
    show figure:set block(above:14.7pt,below:14.7pt)
    show figure.caption:set text(size:11pt)
    show figure.caption:set block(width:100%,sticky:true)
    show figure.caption:set align(left)
    show figure.caption:set par(justify:false,leading:3.7pt)
    show figure.where(kind:table):set figure.caption(position:top)
    set table(align:left+top,inset:3pt)
    show table.cell:set text(size:11pt)
    show footnote.entry:set text(size:10pt)
    set math.equation(numbering:"(1)",number-align:right)
    if has("body") {s("body")}
    if has("bibliography") {
      pagebreak(weak:true)
      heading(level:1,numbering:none,tr([Lähteet],[Referenser],[References]))
      render-bib(s("bibliography"),size:12pt,leading:2.7pt,entry-spacing:5pt,hanging-indent:15pt)
    }
    if has("appendix") {
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:tr([Liite],[Bilaga],[Appendix]))
      show heading.where(level:1):h=>{
        if h.numbering!=none {
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
        }
        h
      }
      set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
      set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
      s("appendix")
    }
  }
}

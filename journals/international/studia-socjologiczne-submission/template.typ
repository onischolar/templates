#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ])
  let au=meta.authors
  let local=meta.lang_code=="pl"
  let T(en,l)=if local{l}else{en}
  let F=T("Figure","Rysunek")
  let TB=T("Table","Tabela")
  set document(title:meta.title,author:if meta.is_blind{()}else{au.map(a=>a.name)})
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:right+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:meta.lang_code)
  set par(justify:true,first-line-indent:(amount:12.5mm,all:true),leading:8.7pt,spacing:8.7pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:13.8pt,below:8.7pt)
  show heading.where(level:2):set text(size:12pt,style:"normal")
  show heading.where(level:3):set text(size:12pt,style:"italic",weight:"bold")
  show heading.where(level:4):set text(size:12pt,style:"italic",weight:"regular")
  show figure.where(kind:image):set figure(supplement:[#F])
  show figure.where(kind:table):set figure(supplement:[#TB])
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:8.7pt)
  show figure.caption:set block(width:100%,sticky:true,above:5pt,below:5pt)
  show figure.caption:set align(left)
  set table(align:left+top)
  show table:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  set math.equation(numbering:"(1)")
  let field(n,b)=if has(b){heading(level:1,numbering:none,n);b}
  let appword=T("Appendix","Załącznik")
  let app-heading(..nums)=if nums.pos().len()==1{[#appword #numbering("A",nums.pos().first()):]}else{numbering("A.1",..nums.pos())}
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==heading and e.numbering==app-heading{
      link(it.target,[#appword #numbering("A.1",..counter(heading).at(e.location()).slice(0,e.level))])
    }else{it}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:app-heading,supplement:[#appword])
    let nr(n)=[#numbering("A",counter(heading).get().first()).#n]
    show figure.where(kind:image):set figure(numbering:nr)
    show figure.where(kind:table):set figure(numbering:nr)
    set math.equation(numbering:n=>[(#nr(n))])
    show heading.where(level:1,numbering:app-heading):it=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      it
    }
    s("appendix")
  }
  let bib-section(n)=if has(s("bibliography")) or has(slots.at("bib_manual",default:none)){
    heading(level:1,numbering:none,n)
    render-bib(slots.bibliography,leading:8.7pt,entry-spacing:8.7pt)
  }
  let authors()=if not meta.is_blind{
    set par(first-line-indent:0pt)
    for a in au{
      text(weight:"bold",a.name);parbreak()
      if has(a.at("affiliation",default:"")){a.at("affiliation",default:"");parbreak()}
      if has(a.at("orcid",default:"")){a.at("orcid",default:"");parbreak()}
      if has(a.at("email",default:"")){a.at("email",default:"");parbreak()}
    }
    s("author-note")
  }
  let abstract(n,b,kw,other:false)={
    if has(b){heading(level:1,numbering:none,n);block(sticky:has(kw),b)}
    if has(kw){parbreak();[#text(weight:"bold",if other{if local{[Keywords]}else{[Słowa kluczowe]}}else{T("Keywords","Słowa kluczowe")}): #kw]}
  }
  show footnote:f=>context{
    let n=counter(footnote).get().first()
    [#metadata((n:n,body:f.body))<studia-note>#link(label("studia-note-"+str(n)),super(str(n)))]
  }
  show footnote.entry:none
  set footnote.entry(separator:[])
  let capture(body)={
    show figure:f=>context{
      if f.kind==image{
        let p=oni-parts(f)
        let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
        let nr=if f.numbering==none{none}else{numbering(f.numbering,n)}
        pdf.artifact([#metadata((kind:f.kind,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},nr:nr))<studia-object>])
        block(above:5pt,below:5pt,[#if f.kind==image{F}else{TB} #nr — #T("see after the text.","zob. na końcu tekstu.")])
      }else{f}
    }
    body
  }
  let part=meta.at("export_part",default:"main")
  if part=="declaration"{
    align(center,strong(T("Author declaration","Oświadczenie autora")))
    align(center,meta.title)
    authors()
    if not meta.is_blind and has(s("declaration")){
      s("declaration")
      v(25pt)
      align(right,line(length:50mm,stroke:0.5pt))
      align(right,T("Signature and date","Podpis i data"))
    }
  }else if part=="response"{
    align(center,strong(T("Response to reviewers","Odpowiedź na recenzje")))
    align(center,meta.title)
    authors()
    s("cover-letter")
  }else{
    align(center,strong(meta.title))
    if not meta.is_blind{
      authors()
      if has(g("short_title")){[#T("Running title","Skrócony tytuł"): #g("short_title")];parbreak()}
    }
    let fund = if meta.is_blind { s("anonymous-funding") }
      else if has(s("funding")) { s("funding") } else { s("anonymous-funding") }
    if has(fund) {
      place(bottom, float: true, block(width: 100%, {
        set par(first-line-indent: 0pt)
        fund
      }))
    }
    abstract(T("Abstract","Streszczenie"),s("abstract"),meta.keywords_list.join(", "))
    abstract(if local{[Abstract]}else{[Streszczenie]},s("abstract-other"),g("keywords_other"),other:true)
    capture({
      field(T("Introduction","Wprowadzenie"),s("introduction"))
      s("body")
      field(T("Conclusions","Wnioski"),s("conclusion"))
      if not meta.is_blind{
        field(T("Acknowledgements","Podziękowania"),s("acknowledgements"))
        field(T("Competing interests","Konflikt interesów"),s("competing-interests"))
        field(T("Data availability","Dostępność danych"),s("data-availability"))
      }
      field(T("Ethics","Etyka"),s("ethics-statement"))
      field(T("AI disclosure","Oświadczenie o AI"),s("ai-declaration"))
      appendix()
      s("tables")
      s("figures")
    })
    context{
      let notes=query(<studia-note>).map(x=>x.value)
      if notes.len()>0 or has(s("notes")){
        heading(level:1,numbering:none,T("Notes","Przypisy"))
        set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
        for n in notes{[#metadata(none)#label("studia-note-"+str(n.n))#super(str(n.n)) #n.body];parbreak()}
        s("notes")
      }
    }
    bib-section(T("References","Bibliografia"))
    context{
      for (i,p) in query(<studia-object>).map(x=>x.value).enumerate(){
        if i==0{pagebreak(weak:true)}else{v(8.7pt)}
        let title=if p.nr==none{none}else{[#if p.kind==image{F}else{TB} #p.nr. #if p.title!=none{p.title}]}
        show figure.where(kind:table):set block(breakable:true)
        figure(p.body,kind:p.kind,caption:title,numbering:none,supplement:[],outlined:false)
        if p.translated!=none{p.translated}
        if p.note!=none{p.note}
      }
    }
    s("figure-legends")
    if not meta.is_blind and has(s("declaration")){block(above:8.7pt,text(style:"italic",T("Export the author declaration separately.","Oświadczenie autora należy wyeksportować oddzielnie.")))}
    if not meta.is_blind and has(s("cover-letter")){block(above:8.7pt,text(style:"italic",T("Export the response to reviewers separately.","Odpowiedź na recenzje należy wyeksportować oddzielnie.")))}
  }
}

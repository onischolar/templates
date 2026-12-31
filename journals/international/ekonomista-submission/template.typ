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
  set page(paper:"us-letter",margin:1in,footer:context align(center,text(font:("Arial",)+latin-sans,size:10pt,fill:rgb("#999999"))[„Ekonomista” | #T("Page","Strona") #counter(page).display("1 / 1",both:true)]))
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:meta.lang_code)
  set par(justify:true,first-line-indent:(amount:0.5in,all:false),leading:8.7pt,spacing:8.7pt)
  set heading(numbering:"1.1.")
  show heading:set text(size:20pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:20pt,below:6pt)
  show heading.where(level:2):set text(size:16pt,style:"normal",weight:"regular")
  show heading.where(level:2):set block(sticky:true,above:18pt,below:6pt)
  show heading.where(level:3):set text(size:14pt,style:"normal",weight:"regular")
  show heading.where(level:3):set block(sticky:true,above:16pt,below:4pt)
  show heading.where(level:4):set text(size:12pt,style:"normal",weight:"regular")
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
    set par(first-line-indent:0pt,justify:false)
    if has(b){text(weight:"bold",n);parbreak();block(sticky:has(kw),b)}
    if has(kw){parbreak();[#text(weight:"bold",if other{if local{[Keywords]}else{[Słowa kluczowe]}}else{T("Keywords","Słowa kluczowe")}): #kw]}
  }
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:it=>block(width:100%,sticky:true,above:5pt,below:5pt,{
    set par(first-line-indent:0pt,leading:8.7pt,justify:false)
    if it.numbering!=none{strong([#it.supplement #context it.counter.display(it.numbering).]);parbreak()}
    it.body
  })
  let part=meta.at("export_part",default:"main")
  show footnote.entry:e=>context{if part=="main" or not query(<ek-source-note>).any(m=>m.value==e.note.location()){e}}
  let source-note(p)=if p!=none{block(width:100%,above:3pt,text(size:10pt,p))}
  let article-body()={
    if has(s("introduction")){heading(level:1,T("Introduction","Wprowadzenie"));s("introduction")}
    s("body")
    if has(s("conclusion")){heading(level:1,T("Conclusion","Wnioski"));s("conclusion")}
    appendix()
    s("tables")
    s("figures")
  }
  let extract(body) = {
    show figure:f=>context{
      if f.kind in (table,image){
        if (part=="tables" and f.kind==table) or (part=="figures" and f.kind==image){
          let p=oni-parts(f)
          let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
          let nr=if f.numbering==none{none}else{numbering(f.numbering,n)}
          pdf.artifact([#metadata((kind:f.kind,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},nr:nr))<ek-object>])
        }
      }
    }
    show table:t=>if part=="tables"{pdf.artifact([#metadata((kind:table,body:t,title:none,note:none,translated:none,nr:none))<ek-object>])}
    body
  }
  if part=="response"{
    text(size:26pt,T("Response to reviewers","Odpowiedź na recenzje"))
    parbreak()
    authors()
    s("cover-letter")
  }else if part in ("tables","figures"){
    set footnote.entry(separator:[])
    block(width:100%,align(left,text(size:15pt,meta.title)))
    {
      show selector(text).or(raw).or(quote):none
      show heading:none
      show ref:none
      show math.equation:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<ek-source-note>])}
      show list:none
      show enum:none
      show parbreak:none
      pdf.artifact(extract(article-body()))
    }
    context{
      for (i,p) in query(<ek-object>).map(x=>x.value).enumerate(){
        if i>0{pagebreak(weak:true)}
        let title=if p.nr==none{none}else{[#strong([#if p.kind==table{TB}else{F} #p.nr.])#parbreak()#if p.title!=none{p.title}]}
        show figure.where(kind:table):set block(breakable:true)
        figure(p.body,kind:p.kind,caption:title,numbering:none,supplement:[],outlined:false)
        if p.translated!=none{p.translated}
        source-note(p.note)
      }
    }
    if part=="figures"{s("figure-legends")}
  }else{
    show: oni-figures.with(layout:p=>{
      if p.above{p.captions}
      p.body
      if not p.above{p.captions}
      source-note(p.note)
      p.footnotes
    })
    authors()
    block(width:100%,{
      set par(first-line-indent:0pt,justify:false,leading:8.7pt)
      text(size:26pt,meta.title)
      parbreak()
      if has(g("title_other")){text(size:15pt,fill:rgb("#666666"),g("title_other"));parbreak()}
    })
    abstract(T("Abstract","Streszczenie"),s("abstract"),meta.keywords_list.join(", "))
    abstract(if local{[Abstract]}else{[Streszczenie]},s("abstract-other"),g("keywords_other"),other:true)
    if has(g("jel_codes")){parbreak();[*JEL:* #g("jel_codes")]}
    article-body()
    if not meta.is_blind{field(T("Acknowledgements","Podziękowania"),s("acknowledgements"))}
    field(T("Conflict of Interest Statement","Oświadczenie o konflikcie interesów"),if meta.is_blind{s("anonymous-competing-interests")}else{s("competing-interests")})
    heading(level:1,numbering:none,T("AI Use Declaration","Oświadczenie o wykorzystaniu AI"))
    if has(s("ai-declaration")){s("ai-declaration")}else if meta.at("ai_use",default:"not-declared")=="no-disclosure"{
      T([The authors did not use AI in any way that requires disclosure under the journal’s policy.],[Autorzy nie korzystali z AI w sposób wymagający ujawnienia zgodnie z polityką czasopisma.])
    }else{T([Declaration not provided.],[Oświadczenie nie zostało złożone.])}
    if not meta.is_blind{field(T("Funding","Informacje o finansowaniu"),s("funding"))}
    field(T("Data availability","Dostępność danych"),if meta.is_blind{s("anonymous-data-availability")}else{s("data-availability")})
    field(T("Ethics","Etyka"),s("ethics-statement"))
    s("figure-legends")
    bib-section(T("References","Bibliografia"))
    if not meta.is_blind and has(s("cover-letter")){block(above:8.7pt,text(style:"italic",T("Export the response to reviewers separately.","Odpowiedź na recenzje należy wyeksportować oddzielnie.")))}
  }
}

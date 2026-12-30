#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let q(k)=k in slots
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let sample=g("pagination")=="example"
  let lift=if g("line_spacing")=="double"{15.6pt}else{8.7pt}
  let style=latin-serif+zh-serif
  let sheet=(paper:"a4",margin:30mm,header:none,numbering:none)
  let next()=pagebreak(weak:true)
  let ink(c,s:12pt,f:style,w:"regular",step:6pt)={
    set text(font:f,size:s,weight:w,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,spacing:step,leading:step,justify:false)
    c
  }
  let cen(c,..a)=align(center,ink(c,..a))
  let form(title,c)=page(..sheet,footer:none,{
    cen(title,s:16pt,w:"bold");v(14pt);c
  })
  set document(title:meta.title,author:names)
  page(..sheet,footer:none,{
    align(center,image("ntu-singapore-cover-logo.png",width:110mm,alt:"Nanyang Technological University, Singapore"));v(1fr)
    cen(upper(meta.title),s:19pt,f:latin-sans,w:"bold",step:11pt);v(1fr)
    if not blind and names.len()>0{cen(upper(names.join(", ")),s:16pt,f:latin-sans,w:"bold")}
    v(12pt);cen([SCHOOL OF MECHANICAL AND AEROSPACE ENGINEERING],s:12pt,f:latin-sans)
    v(14pt);cen([A DISSERTATION SUBMITTED IN PARTIAL FULFILMENT OF],s:12pt,f:latin-sans)
    v(6pt);cen([THE REQUIREMENTS FOR THE DEGREE OF],s:12pt,f:latin-sans)
    v(8pt);cen([MASTER OF SCIENCE#if g("programme")!=""{[ IN #upper(g("programme"))]}],s:12pt,f:latin-sans)
    if g("year")!=""{v(9pt);cen(g("year"),f:latin-sans)}
  })
  if not blind{
    if g("originality_pdf")!=""{oni-embed-pdf-pages(g("originality_pdf"),pages:(1,))}
    else{form([Statement of Originality],{
      set par(leading:8pt,spacing:8pt)
      [I hereby certify that the work embodied in this thesis is the result of original research, is free of plagiarised materials, and has not been submitted for a higher degree to any other University or Institution.]
      v(14pt);strong([Disclosure on AI Use:])
      let selection=g("ai_use")
      if selection=="A"{
        parbreak();[I hereby declare that GenAI (or any AI-assisted tool) was not used in the preparation of this thesis.]
      }
      if selection in ("B","BC") and g("ai_tool")!=""{
        parbreak();[I hereby declare that #g("ai_tool") was used to improve the clarity and readability of this thesis#if g("ai_purpose")!=""{[, #g("ai_purpose")]}. I also declare that I have abided by NTU’s Policy on the Use of GenAI in Research, and I have reviewed and edited the content as needed after using this tool, and I take full responsibility for the content of this thesis.]
      }
      if selection in ("C","BC") and g("ai_research_tool")!=""{
        parbreak();[I hereby declare that #g("ai_research_tool") was used in this thesis as it is an essential component of the research design and/or methodology. Details of the usage are provided in the Methods section of this thesis. I also declare that I have abided by NTU’s Policy on the Use of GenAI in Research.]
      }
      v(30mm);grid(columns:(1fr,1fr),[...................  Date],[...........................  #names.join(", ")])
    })}
    if g("supervisor_pdf")!=""{oni-embed-pdf-pages(g("supervisor_pdf"),pages:(1,))}
    else{form([Supervisor Declaration Statement],{
      set par(leading:8pt,spacing:8pt)
      [I have reviewed the content and presentation style of this thesis and declare it is free of plagiarism and of sufficient grammatical clarity to be examined. To the best of my knowledge, the research and writing are those of the candidate except as acknowledged in the Author Attribution Statement. I confirm that the investigations were conducted in accord with the ethics policies and integrity standards of Nanyang Technological University and that the research data are presented honestly and without prejudice.]
      v(30mm);grid(columns:(1fr,1fr),[...................  Date],[...........................  #g("supervisor")])
    })}
    if g("attribution_pdf")!=""{
      oni-embed-pdf-pages(g("attribution_pdf"),pages:range(1,calc.max(1,g("attribution_pages"))+1))
    }else{form([Authorship Attribution Statement],{
      set par(leading:8pt,spacing:8pt)
      if g("published_material")=="none"{
        [This thesis does not contain any materials from papers published in peer-reviewed journals or from papers accepted at conferences in which I am listed as an author.]
      }else if g("published_material")=="listed" and q("attribution"){slots.attribution}
      v(30mm);grid(columns:(1fr,1fr),[...................  Date],[...........................  #names.join(", ")])
    })}
  }
  let folio(fmt)=context cen(counter(page).display(fmt),s:11pt)
  set page(..sheet,footer:folio(if sample{"i"}else{"1"}),footer-descent:9mm)
  counter(page).update(1)
  set text(font:style,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"en")
  set par(leading:lift,spacing:lift,justify:true,first-line-indent:0pt)
  let nodes(x)=if x.func()==[].func(){x.children}else{(x,)}
  let body=nodes(slots.body)
  let root(x)=x.func()==heading and x.depth==1
  let front(c,listed:true)={next();heading(c,numbering:none,outlined:listed)}
  show heading:it=>{
    let l=it.level
    let label=context if it.numbering!=none{counter(heading).display(it.numbering)}
    let c=ink([#label#if it.numbering!=none{h(.7em)}#it.body],s:(17pt,14pt,12pt).at(calc.min(3,l)-1),w:"bold")
    block(width:100%,sticky:true,above:if l==1{12pt}else{9pt},below:8pt,if l==1{align(center,c)}else{c})
  }
  if q("abstract"){front([Abstract]);slots.abstract}
  else if q("abstract-en"){front([Abstract]);slots.at("abstract-en")}
  if not blind and q("acknowledgements"){front([Acknowledgment]);slots.acknowledgements}
  let pics=figure.where(kind:image)
  let tabs=figure.where(kind:table)
  if body.any(root){
    front([Table of Contents],listed:false)
    show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
      #it.body()#h(.4em)#box(width:1fr,it.fill)#h(.4em)
      #context{
        let cut=query(<mae-body>).at(0,default:none)
        let fmt=if sample and (cut==none or it.element.location().page() < cut.location().page()){"i"}else{"1"}
        numbering(fmt,..counter(page).at(it.element.location()))
      }
    ]))
    outline(title:none,depth:4,indent:1.15em)
    if q("abbreviations"){front([List of Abbreviations]);slots.abbreviations}
    context{
      if query(pics).len()>0{front([List of Figures]);outline(title:none,target:pics)}
      if query(tabs).len()>0{front([List of Tables]);outline(title:none,target:tabs)}
    }
    if q("symbols"){front([List of Symbols]);slots.symbols}
  }
  next()
  set page(..sheet,footer:folio("1"),footer-descent:9mm)
  if sample{counter(page).update(1)}
  [#metadata(none)<mae-body>]
  let original-heading(x,body)={
    let fields=x.fields()
    let tag=fields.remove("label",default:none)
    let old-body=fields.remove("body")
    fields.insert("numbering",none)
    let hd=heading(..fields,body)
    if tag!=none{[#hd#tag]}else{hd}
  }

  set heading(numbering:(..ns)=>{
    let a=ns.pos()
    if a.len()==1{[Chapter #a.first()]}else{numbering("1.1",..a)}
  })
  set figure.caption(separator:h(.55em))
  show pics:set figure(supplement:[Figure])
  show tabs:set figure(supplement:[Table])
  show tabs:set figure.caption(position:top)
  show figure.caption:set align(center)
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  let reset()={counter(pics).update(0);counter(tabs).update(0);counter(math.equation).update(0)}
  {
    set par(first-line-indent:18pt)
    show figure.caption:set par(first-line-indent:0pt)
    show table.cell:set par(first-line-indent:0pt)
    show footnote.entry:set par(first-line-indent:0pt)
  let ch=0
  for x in body{
    if root(x){if ch>0{next()};ch+=1;reset();x}
    else{
      let m=calc.max(1,ch)
      set figure(numbering:k=>numbering("1.1",m,k))
      set math.equation(numbering:k=>[(#m.#k)],number-align:right)
      x
    }
  }
  }
  if slots.bibliography!=none and slots.bibliography!=[]{front([References]);render-bib(slots.bibliography,size:12pt,leading:lift,entry-spacing:lift)}
  if q("appendix"){
    set par(first-line-indent:18pt)
    show figure.caption:set par(first-line-indent:0pt)
    show table.cell:set par(first-line-indent:0pt)
    show footnote.entry:set par(first-line-indent:0pt)
    let a=0
    let items=nodes(slots.appendix)
    let k=items.position(root)
    let prefix=if k==none{()}else{items.slice(0,k)}
    if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
    if k==none{front([Appendix A]);a+=1;reset()}
    for x in items.slice(if k==none{0}else{k}){
      if root(x){a+=1;next();original-heading(x,[Appendix #numbering("A",a)#h(.5em)#text(size:0pt)[ ]#x.body]);reset()
        if a==1{
          let key=numbering("A",a)
          set figure(numbering:k=>[#key.#k])
          set math.equation(numbering:k=>[(#key.#k)],number-align:right)
          prefix.join()
        }
      }
      else{
        let key=numbering("A",calc.max(1,a))
        set figure(numbering:k=>[#key.#k])
        set math.equation(numbering:k=>[(#key.#k)],number-align:right)
        x
      }
    }
  }
}

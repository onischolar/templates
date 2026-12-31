#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  let review-anonymous = meta.is_blind
  let slots = if review-anonymous {
    let result = slots
    for (original, safe) in (("data-availability", "data-availability-blind"),) {
      if original in result { let _ = result.remove(original) }
      if safe in result { result.insert(original, result.at(safe)) }
    }
    result
  } else { slots }
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"",())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let double=true
  let bs=if double{10pt}else{12pt}
  let lead=2pt
  let blue=rgb("#08779e")
  let small=if double{8pt}else{12pt}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let nums(..args)={
    let n=args.pos()
    if n.len()==1{numbering("I.",n.last())}
    else if n.len()==2{numbering("A.",n.last())}
    else if n.len()==3{numbering("1)",n.last())}
    else{numbering("a)",n.last())}
  }
  let section(k,t)={
    if has(s(k)){
      heading(numbering:none,t)
      s(k)
    }
  }
  let refs()={
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none)[References]
      render-bib(s("bibliography"),size:small,leading:lead,entry-spacing:lead)
    }
  }
  let notice(t)=block(width:100%,above:5pt,below:4pt,text(style:"italic",t))
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:(left:54pt,right:54pt,top:46pt,bottom:42pt),columns:2,numbering:"1",number-align:bottom+right)
  set columns(gutter:18pt)
  set text(font:latin-serif,size:bs,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:(amount:4.2mm,all:true))
  set heading(numbering:nums)
  show heading:set text(size:bs,weight:"regular")
  show heading:set block(width:100%,above:8pt,below:3pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2).or(heading.where(level:5).or(heading.where(level:6).or(heading.where(level:7).or(heading.where(level:8).or(heading.where(level:9))))))):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set text(font:latin-sans,size:9pt,weight:"bold",fill:blue)
  show heading.where(level:1):h=>upper(h)
  show heading.where(level:2):set text(font:latin-sans,weight:"bold",style:"italic",size:9pt)
  show heading.where(level:3):it=>context [#h(4.2mm)#emph[#if it.numbering!=none{numbering(it.numbering,..counter(heading).at(it.location()))} #it.body:]#h(.35em)]
  show heading.where(level:4):it=>context [#h(4.2mm)#emph[#if it.numbering!=none{numbering(it.numbering,..counter(heading).at(it.location()))} #it.body:]#h(.35em)]
  set math.equation(numbering:"(1)")
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==math.equation and e.numbering!=none and r.supplement==auto{
      link(r.target,numbering(e.numbering,..counter(math.equation).at(e.location())))
    }else if e!=none and e.func()==figure and e.kind==table and e.numbering!=none and r.supplement==auto{
      link(r.target,[Table #numbering(e.numbering,..counter(figure.where(kind:table)).at(e.location()))])
    }else{r}
  }
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[FIGURE])
  show figure.where(kind:image):set figure.caption(separator:[. #h(.45em)])
  show figure.where(kind:table):set figure(supplement:[TABLE],numbering:"I")
  show figure.where(kind:table):set figure.caption(position:top,separator:linebreak())
  show figure.caption:set text(font:latin-sans,size:8pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show figure.caption.where(kind:table):set align(center)
  show figure.caption.where(position:top):set block(sticky:true)
  show table:set text(size:small)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set table(inset:(x:3pt,y:3pt))
  show footnote.entry:set text(size:small)
  show footnote.entry:set par(first-line-indent:(amount:4.2mm,all:true),leading:if double{1pt}else{lead},spacing:if double{1pt}else{lead})
  if mode=="graphical-abstract"{
    set page(paper:"us-letter",margin:1in,columns:1,header:none,footer:none,numbering:none)
    if has(s("graphical-abstract")){
      show figure:f=>f.body
      align(center,s("graphical-abstract"))
    }
    return
  }
  if mode=="cover-letter"{
    set page(columns:1,margin:1in,numbering:none)
    set text(size:11pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:6pt,justify:false)
    if has(meta.title){block(width:100%,below:12pt,text(size:14pt,weight:"bold",meta.title))}
    if named and has(s("cover-letter")){s("cover-letter")}
    return
  }
  if mode=="response"{
    set page(columns:1,margin:1in)
    section("reviewer-response",[Response to Reviewers])
    return
  }
  if mode=="supplement"{
    set page(columns:1)
    if has(s("supplementary")){
      heading(numbering:none)[Supplementary Material]
      s("supplementary")
      refs()
    }
    return
  }
  let affs=authors.map(units).flatten().dedup()
  if has(meta.title) or authors.len()>0 or has(s("abstract")) or meta.keywords_list.len()>0 {
    let front=block(width:100%,{
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
      if has(meta.title){block(width:100%,below:8pt,align(center,text(font:latin-sans,size:22pt,weight:"bold",fill:blue,meta.title)))}
      if authors.len()>0{
        block(width:100%,align(center,text(font:latin-sans,size:10pt,weight:"bold",authors.map(a=>[
          #upper(a.name)#if units(a).len()>0{super(units(a).map(u=>str(affs.position(x=>x==u)+1)).join(","))}
        ]).join([, ],last:[, and ]))))
        if has(g("member_grade")){align(center,text(font:latin-sans,size:9pt,emph(g("member_grade"))))}
        for (i,u) in affs.enumerate(){align(center,text(size:7pt,[#super(str(i+1))#u]))}
        let corr=authors.filter(a=>a.at("corresponding",default:false))
        if corr.len()>0{v(5pt);align(center,text(font:latin-sans,size:7pt,[
          CORRESPONDING AUTHOR#if corr.len()>1{[S]}: #corr.map(a=>[#a.name#if has(a.at("email",default:"")){[ (e-mail: #a.email)]}]).join("; ")
        ]))}
        if has(s("contact-details")){align(center,text(size:7pt,s("contact-details")))}
        if has(g("paper_note")){align(center,text(size:8pt,g("paper_note")))}
        if has(s("author-note")){align(center,text(size:8pt,s("author-note")))}
        if has(s("funding")){align(center,text(size:8pt,s("funding")))}
      }
      v(12pt)
      block(width:100%,inset:(left:18pt,right:18pt),{
        set par(first-line-indent:0pt,leading:2pt,spacing:4pt,justify:true)
        if has(s("abstract")){block(width:100%,below:7pt,[#text(font:latin-sans,weight:"bold",fill:blue)[ABSTRACT] #s("abstract")])}
        if meta.keywords_list.len()>0{block(width:100%,[#text(font:latin-sans,weight:"bold",fill:blue)[INDEX TERMS] #meta.keywords_list.sorted(key:lower).join(", ")])}
      })
    })
    place(top,scope:"parent",float:true,clearance:14pt,front)
  }
  section("nomenclature",[Nomenclature])
  oni-run-in-headings(slots.at("body",default:[]),levels:(3,4))
  if has(s("appendix")){
    let a=s("appendix")
    let nodes=if a.has("children"){a.children}else{(a,)}
    let majors=nodes.filter(x=>x.func()==heading and x.depth==1)
    let multiple=majors.len()>1
    counter(heading).update(0)
    {
      set heading(numbering:if multiple{"A.1"}else{none},supplement:[Appendix])
      show heading.where(level:1):h=>context{
        let n=counter(heading).at(h.location())
        block(width:100%,above:8pt,below:3pt,sticky:true,align(center,smallcaps([
          Appendix#if multiple{[ #numbering("A",n.first())]}
          #if h.body not in ([],[Appendix]){linebreak();h.body}
        ])))
      }
      if majors.len()==0{block(width:100%,above:8pt,below:3pt,sticky:true,align(center,smallcaps[Appendix]))}
      a
    }
  }
  if (named and has(s("acknowledgements"))) or has(s("ai-declaration")){
    heading(numbering:none)[Acknowledgment]
    if named and has(s("acknowledgements")){s("acknowledgements")}
    if has(s("ai-declaration")){parbreak();s("ai-declaration")}
  }
  if named{
    section("author-contributions",[Author Contributions])
    section("competing-interests",[Competing Interests])
  }
  section("data-availability",[Data Availability])
  refs()
  if named and (has(s("biography")) or has(s("author-biographies"))){
    if mode in ("main","preview"){
      heading(numbering:none)[Author Biographies]
      set text(size:8pt)
      set par(leading:2pt,spacing:3pt)
      show image:set image(width:1in,height:1.25in,fit:"contain")
      show figure.where(kind:image):set figure(numbering:none)
      show figure.where(kind:image):f=>align(left,f.body)
      s("biography")
      s("author-biographies")
    }else{
      notice([Author biographies are supplied with the accepted manuscript, when required.])
    }
  }
  if mode=="preview"{
    if has(s("reviewer-response")){pagebreak(weak:true);section("reviewer-response",[Response to Reviewers])}
    if has(s("graphical-abstract")){
      pagebreak(weak:true)
      heading(numbering:none)[Graphical Abstract]
      {
        show figure:set figure(numbering:none)
        show figure:f=>f.body
        s("graphical-abstract")
      }
    }
    if has(s("supplementary")){pagebreak(weak:true);section("supplementary",[Supplementary Material])}
    if named and has(s("cover-letter")){pagebreak(weak:true);section("cover-letter",[Cover Letter])}
  }else{
    if has(s("reviewer-response")){notice([Response to reviewers is supplied separately.])}
    if has(s("graphical-abstract")){notice([Graphical abstract is supplied as a separate submission file for peer review.])}
    if has(s("supplementary")){notice([Supplementary material is supplied as a separate submission file.])}
    if named and has(s("cover-letter")){notice([Cover letter is a separate submission item.])}
  }
}


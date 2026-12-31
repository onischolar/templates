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
  let navy=rgb("#004981")
  let cyan=rgb("#1597b2")
  let cream=rgb("#fcf5e9")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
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
      render-bib(s("bibliography"),size:8pt,leading:2pt,entry-spacing:2pt)
    }
  }
  let notice(t)=block(width:100%,above:5pt,below:4pt,text(style:"italic",t))
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:(x:48pt,top:54pt,bottom:48pt),columns:2,numbering:none,header:context {
    set text(font:latin-sans,size:7pt)
    block(width:100%,stroke:(bottom:.7pt+cyan),inset:(bottom:3pt),{
      [IEEE TRANSACTIONS ON ULTRASONICS]
      h(1fr)
      counter(page).display("1")
    })
  })
  set columns(gutter:12pt)
  set text(font:latin-serif,size:10pt,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:2pt,spacing:2pt,justify:true,first-line-indent:(amount:4.2mm,all:true))
  set heading(numbering:nums)
  show heading:set text(size:10pt,weight:"regular")
  show heading:set block(width:100%,above:8pt,below:3pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2).or(heading.where(level:5).or(heading.where(level:6).or(heading.where(level:7).or(heading.where(level:8).or(heading.where(level:9))))))):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):h=>align(center,text(font:latin-sans,fill:navy,smallcaps(h)))
  show heading.where(level:2):set text(font:latin-sans,fill:navy,style:"italic")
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
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:image):set figure.caption(separator:[. #h(.45em)])
  show figure.where(kind:table):set figure(supplement:[TABLE],numbering:"I")
  show figure.where(kind:table):set figure.caption(position:top,separator:linebreak())
  show figure.caption:set text(size:8pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  show figure.caption.where(kind:table):set align(center)
  show figure.caption.where(position:top):set block(sticky:true)
  show table:set text(size:8pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set table(inset:(x:3pt,y:3pt))
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:(amount:4.2mm,all:true),leading:1pt,spacing:1pt)
  if mode=="graphical-abstract"{
    set page(paper:"us-letter",margin:1in,columns:1,header:none,footer:none,numbering:none)
    if has(s("graphical-abstract")){
      show figure:f=>{
        f.body
        if f.caption!=none{f.caption.body}
      }
      align(center,s("graphical-abstract"))
    }
    return
  }
  if mode=="cover-letter"{
    set page(columns:1,margin:1in,header:none,numbering:none)
    set text(size:11pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:6pt,justify:false)
    if has(meta.title){block(width:100%,below:12pt,text(size:14pt,weight:"bold",meta.title))}
    if named and has(s("cover-letter")){s("cover-letter")}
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
  if has(meta.title) or authors.len()>0 or has(s("abstract")) or meta.keywords_list.len()>0 or has(s("graphical-abstract")){
    place(top,scope:"parent",float:true,clearance:30pt,block(width:100%,{
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
      if has(meta.title){block(width:100%,below:10pt,align(center,text(font:latin-sans,fill:navy,size:24pt,meta.title)))}
      if authors.len()>0{
        block(width:100%,align(center,text(font:latin-sans,size:11pt,[
          #authors.map(a=>a.name).join(", ",last:" and ")#if has(g("member_grade")){[, #emph(g("member_grade"))]}
        ])))
      }
      if has(s("abstract")) or meta.keywords_list.len()>0 or has(s("graphical-abstract")){
        block(width:100%,above:10pt,fill:cream,stroke:(top:.6pt+cyan,bottom:.6pt+cyan),inset:10pt,{
          set text(font:latin-sans,size:9pt,weight:"bold")
          set par(first-line-indent:0pt,justify:true,leading:1.5pt,spacing:4pt)
          let abs=if has(s("abstract")){[#text(fill:cyan,style:"italic")[Abstract]—#s("abstract")]}
          if has(s("graphical-abstract")){
            grid(columns:(1.1fr,1fr),gutter:10pt,abs,{
              set figure(numbering:none)
              show figure:f=>{
        f.body
        if f.caption!=none{f.caption.body}
      }
              align(center,s("graphical-abstract"))
            })
          }else{abs}
          if meta.keywords_list.len()>0{parbreak();[#text(fill:cyan,style:"italic")[Index Terms]—#meta.keywords_list.sorted(key:lower).join(", ")]}
        })
      }
    }))
  }
  if named and (authors.any(a=>units(a).len()>0 or has(a.at("email",default:""))) or has(s("funding")) or has(g("paper_note")) or has(s("author-note")) or has(s("contact-details"))){
    footnote(numbering:n=>"",{
      if has(g("paper_note")){g("paper_note");parbreak()}
      if has(s("author-note")){s("author-note");parbreak()}
      if has(s("contact-details")){s("contact-details");parbreak()}
      for a in authors{
        let u=units(a)
        if u.len()>0 or has(a.at("email",default:"")){
          [#a.name#if u.len()>0{[ is with #u.join("; ")]}#if has(a.at("email",default:"")){[ (e-mail: #a.email)]}.]
          parbreak()
        }
      }
      if has(s("funding")){s("funding");parbreak()}
    })
    counter(footnote).update(0)
  }
  let highlights-box()={
  if has(s("highlights")){
    place(top,scope:"parent",float:true,clearance:12pt,block(width:100%,fill:cream,stroke:(top:.6pt+cyan,bottom:.6pt+cyan),inset:10pt,{
      set text(font:latin-sans,size:9pt,weight:"bold")
      set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:3pt)
      s("highlights")
    }))
  }
  }
  section("nomenclature",[Nomenclature])
  let body=slots.at("body",default:[])
  if has(s("highlights")){
    let nodes=if body.has("children"){body.children}else{(body,)}
    let mains=nodes.enumerate().filter(pair=>pair.at(1).func()==heading and pair.at(1).depth==1)
    if mains.len()>1{
      let split=mains.at(1).first()
      oni-run-in-headings(nodes.slice(0,split).join(),levels:(3,4))
      highlights-box()
      oni-run-in-headings(nodes.slice(split).join(),levels:(3,4))
    }else{
      highlights-box()
      oni-run-in-headings(body,levels:(3,4))
    }
  }else{oni-run-in-headings(body,levels:(3,4))}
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
    if mode in ("preview","main"){
      heading(numbering:none)[Author Biographies]
      set text(size:8pt)
      set par(leading:2pt,spacing:3pt)
      show image:set image(width:1in,height:1.25in,fit:"contain")
      show figure.where(kind:image):set figure(numbering:none)
      show figure.where(kind:image):f=>align(left,f.body)
      s("biography")
      s("author-biographies")
    }else{
      notice([Author biographies are not required for this article type. Complete proof retains them.])
    }
  }
  if mode=="preview"{
    if has(s("supplementary")){pagebreak(weak:true);section("supplementary",[Supplementary Material])}
    if named and has(s("cover-letter")){pagebreak(weak:true);section("cover-letter",[Cover Letter])}
  }else{
    if has(s("supplementary")){notice([Supplementary material: Not included in this manuscript.])}
    if named and has(s("cover-letter")){notice([Cover letter is a separate submission item.])}
  }
}

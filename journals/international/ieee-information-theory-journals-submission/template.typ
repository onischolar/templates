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
  let mode=g("document_part",d:"review")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let accepted=mode in ("final","preview")
  let body-size=if accepted{10pt}else{12pt}
  let lead=if accepted{2pt}else{15.6pt}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let details(a)=(
    ..units(a),a.at("address",default:""),a.at("phone",default:""),a.at("fax",default:"")
  ).filter(has).dedup()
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
      if has(s("bibliography")){render-bib(s("bibliography"),size:if accepted{8pt}else{12pt},leading:lead,entry-spacing:lead)}
      else {s("bib_manual")}
    }
  }
  let notice(t)=block(width:100%,above:5pt,below:4pt,text(style:"italic",t))
  set document(title:if has(meta.title){meta.title}else{none},author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:if accepted{48pt}else{1in},columns:if accepted{2}else{1},numbering:"1",number-align:top+right)
  set columns(gutter:12pt)
  set text(font:latin-serif,size:body-size,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:(amount:4.2mm,all:true))
  set heading(numbering:nums)
  show heading:set text(size:body-size,weight:"regular")
  show heading:set block(width:100%,above:if accepted{8pt}else{15.6pt},below:if accepted{3pt}else{15.6pt},sticky:true)
  show heading.where(level:1).or(heading.where(level:2).or(heading.where(level:5).or(heading.where(level:6).or(heading.where(level:7).or(heading.where(level:8).or(heading.where(level:9))))))):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):h=>align(center,smallcaps(h))
  show heading.where(level:2):set text(style:"italic")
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
  show figure.caption:set text(size:if accepted{8pt}else{12pt})
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show figure.caption.where(kind:table):set align(center)
  show figure.caption.where(position:top):set block(sticky:true)
  show table:set text(size:if accepted{8pt}else{12pt})
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set table(inset:(x:3pt,y:3pt))
  show footnote.entry:set text(size:if accepted{8pt}else{12pt})
  show footnote.entry:set par(first-line-indent:(amount:4.2mm,all:true),leading:if accepted{1pt}else{lead},spacing:if accepted{1pt}else{lead})
  let front()=block(width:100%,{
      set par(first-line-indent:0pt,leading:if accepted{5pt}else{lead},spacing:if accepted{5pt}else{lead},justify:false)
      if has(meta.title){block(width:100%,below:10pt,align(center,text(size:if accepted{24pt}else{18pt},meta.title)))}
      if authors.len()>0{
        block(width:100%,align(center,text(size:if accepted{11pt}else{12pt},[
          #authors.map(a=>a.name).join(", ",last:" and ")#if has(g("member_grade")){[, #emph(g("member_grade"))]}
        ])))
      }
  })
  if mode=="cover-letter"{
    set page(columns:1,margin:1in,header:none,footer:none,numbering:none)
    if named{section("cover-letter",[Cover Letter])}
    return
  }
  if mode=="graphical-abstract"{
    set page(columns:1,margin:1in,header:none,footer:none,numbering:none)
    if has(s("graphical-abstract")){set figure(numbering:none);align(center,s("graphical-abstract"))}
    return
  }
  if mode=="supplement"{
    set page(columns:1,margin:1in)
    section("supplementary",[Supplementary Material])
    refs()
    return
  }
  if has(meta.title) or authors.len()>0{if accepted{place(top,scope:"parent",float:true,clearance:30pt,front())}else{front();v(12pt)}}
  if named and (authors.any(a=>details(a).len()>0 or has(a.at("email",default:""))) or has(s("funding")) or has(g("paper_note")) or has(s("author-note")) or has(s("contact-details"))){
    footnote(numbering:n=>"",{
      if has(g("paper_note")){g("paper_note");parbreak()}
      if has(s("author-note")){s("author-note");parbreak()}
      if has(s("contact-details")){s("contact-details");parbreak()}
      for a in authors{
        let u=details(a)
        if u.len()>0 or has(a.at("email",default:"")){
          [#a.name#if a.at("corresponding",default:false)==true{[ (corresponding author)]}#if u.len()>0{[ is with #u.join("; ")]}#if has(a.at("email",default:"")){[ (e-mail: #a.email)]}.]
          parbreak()
        }
      }
      if has(s("funding")){s("funding");parbreak()}
    })
    counter(footnote).update(0)
  }
  if has(s("abstract")){
    block(width:100%,above:3pt,below:6pt,{
      set par(first-line-indent:(amount:4.2mm,all:true))
      text(size:if accepted{9pt}else{12pt},weight:"bold",[#emph[Abstract]—#s("abstract")])
    })
  }
  if meta.keywords_list.len()>0{
    block(width:100%,below:6pt,text(size:if accepted{9pt}else{12pt},weight:"bold",[#emph[Index Terms]—#meta.keywords_list.sorted(key: lower).join(", ")]))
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
        block(width:100%,above:if accepted{8pt}else{15.6pt},below:if accepted{3pt}else{15.6pt},sticky:true,align(center,smallcaps([
          Appendix#if multiple{[ #numbering("A",n.first())]}
          #if h.body not in ([],[Appendix]){linebreak();h.body}
        ])))
      }
      if majors.len()==0{block(width:100%,above:if accepted{8pt}else{15.6pt},below:if accepted{3pt}else{15.6pt},sticky:true,align(center,smallcaps[Appendix]))}
      a
    }
  }
  if has(s("figures")){section("figures",[Figures])}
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
    if accepted{
      heading(numbering:none)[Author Biographies]
      set text(size:8pt)
      set par(leading:2pt,spacing:3pt)
      show image:set image(width:1in,height:1.25in,fit:"contain")
      show figure.where(kind:image):set figure(numbering:none)
      show figure.where(kind:image):f=>if mode=="preview"{align(left,f.body)}else{notice([Biographical photos are retained in the complete proof but omitted from the accepted manuscript.])}
      s("biography")
      s("author-biographies")
    }else{
      notice([Author biographies are supplied with the accepted manuscript.])
    }
  }
  if mode=="preview"{
    if has(s("supplementary")){pagebreak(weak:true);section("supplementary",[Supplementary Material])}
    if named and has(s("cover-letter")){pagebreak(weak:true);section("cover-letter",[Cover Letter])}
    if has(s("graphical-abstract")){
      pagebreak(weak:true)
      heading(numbering:none)[Graphical Abstract]
      {
        show figure:set figure(numbering:none)
        s("graphical-abstract")
      }
    }
  }else{
    if has(s("graphical-abstract")){notice([Graphical abstract is submitted separately.])}
    if has(s("supplementary")){notice([Supporting material is submitted separately.])}
    if named and has(s("cover-letter")){notice([Cover letter is submitted separately.])}
  }
}

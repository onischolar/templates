#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show:oni-academic-defaults
  let s(k)=slots.at(if (meta.is_blind) and k in ("data-availability",) {k+"-blind"} else {k},default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"",())
  let mode=g("document_part",d:"submission")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let corresponding=authors.find(a=>a.at("corresponding",default:false))
  let body-size=10pt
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
      if has(s("bibliography")){render-bib(s("bibliography"),size:8pt,leading:2pt,entry-spacing:2pt)}
      else {s("bib_manual")}
    }
  }
  let notice(t)=block(width:100%,above:5pt,below:4pt,text(style:"italic",t))
  set document(title:if has(meta.title){meta.title}else{none},author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:(x:48pt,top:48pt,bottom:48pt),columns:2,numbering:none,header:context {
    let marks=query(<mwtl-letter-start>)
    if marks.len()>0{
      let number=here().page()-marks.first().location().page()+1
      if number>0{align(right,str(number))}
    }
  })
  set columns(gutter:12pt)
  set text(font:latin-serif,size:body-size,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:2pt,spacing:2pt,justify:true,first-line-indent:(amount:4.2mm,all:true))
  set heading(numbering:nums)
  show heading:set text(size:body-size,weight:"regular")
  show heading:set block(width:100%,above:8pt,below:3pt,sticky:true)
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
  show figure.caption:set text(size:8pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  show figure.caption.where(kind:table):set align(center)
  show figure.caption.where(position:top):set block(sticky:true)
  show table:set text(size:8pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set table(inset:(x:3pt,y:3pt))
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:(amount:4.2mm,all:true),leading:1pt,spacing:1pt)
  let letter-front()={
    heading(numbering:none)[Cover Letter]
    if has(g("previous_id")){[Previous manuscript ID: #g("previous_id")];parbreak()}
    s("cover-letter")
    if has(s("author-contributions")){section("author-contributions",[Author Contributions])}
  }
  if mode=="cover-letter"{
    set page(columns:1,margin:1in,numbering:none)
    if named and (has(s("cover-letter")) or has(g("previous_id")) or has(s("author-contributions"))){letter-front()}
    return
  }
  if mode=="response"{
    set page(columns:1,margin:1in,numbering:none)
    if named{section("response-to-reviewers",[Response to Reviewers])}
    return
  }
  if mode in ("submission","preview") and (has(s("graphical-abstract")) or (named and (has(s("cover-letter")) or has(g("previous_id")) or has(s("author-contributions"))))){
    {
      set page(columns:1,margin:1in,numbering:none,header:none,footer:none)
      set text(size:12pt)
      set par(leading:3pt,spacing:6pt,first-line-indent:0pt,justify:false)
      if named and (has(s("cover-letter")) or has(g("previous_id")) or has(s("author-contributions"))){letter-front();pagebreak(weak:true)}
      if has(s("graphical-abstract")){
        heading(numbering:none)[Graphical Abstract]
        set figure(numbering:none)
        align(center,s("graphical-abstract"))
        pagebreak(weak:true)
      }
    }
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
  }
  [#metadata(none)<mwtl-letter-start>]
  if has(meta.title) or authors.len()>0{
    place(top,scope:"parent",float:true,clearance:30pt,block(width:100%,{
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
      if has(meta.title){block(width:100%,below:10pt,align(center,text(size:24pt,meta.title)))}
      if authors.len()>0{
        block(width:100%,align(center,text(size:11pt,[
          #authors.map(a=>a.name).join(", ",last:" and ")#if has(g("member_grade")){[, #emph(g("member_grade"))]}
        ])))
      }
    }))
  }
  if named and (authors.any(a=>details(a).len()>0 or has(a.at("email",default:"")) or a.at("corresponding",default:false)) or has(s("funding")) or has(g("paper_note")) or has(s("author-note")) or has(s("contact-details"))){
    footnote(numbering:n=>"",{
      if has(g("paper_note")){g("paper_note");parbreak()}
      if has(s("author-note")){s("author-note");parbreak()}
      if has(s("contact-details")){s("contact-details");parbreak()}
      for a in authors{
        let u=details(a)
        if u.len()>0 or has(a.at("email",default:"")){
          [#a.name#if u.len()>0{[ is with #u.join("; ")]}#if has(a.at("email",default:"")){[ (e-mail: #a.email)]}.]
          parbreak()
        }
      }
      if has(s("funding")){s("funding");parbreak()}
      if corresponding!=none{[Corresponding author: #corresponding.name#if has(corresponding.at("email",default:"")){[, #corresponding.email]}.];parbreak()}
    })
    counter(footnote).update(0)
  }
  if has(s("abstract")){
    block(width:100%,above:3pt,below:6pt,{
      set par(first-line-indent:(amount:4.2mm,all:true))
      text(size:9pt,weight:"bold",[#emph[Abstract]—#s("abstract")])
    })
  }
  if meta.keywords_list.len()>0{
    block(width:100%,below:6pt,text(size:9pt,weight:"bold",[#emph[Index Terms]—#meta.keywords_list.sorted(key: lower).join(", ")]))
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
  if has(s("figures")){section("figures",[Figures])}
  if has(s("supplementary")){section("supplementary",[Supplementary Material])}
  if (named and has(s("acknowledgements"))) or has(s("ai-declaration")){
    heading(numbering:none)[Acknowledgment]
    if named and has(s("acknowledgements")){s("acknowledgements")}
    if has(s("ai-declaration")){parbreak();s("ai-declaration")}
  }
  if named{
    section("competing-interests",[Competing Interests])
  }
  section("data-availability",[Data Availability])
  refs()
  if named and (has(s("biography")) or has(s("author-biographies"))){
    if mode=="preview"{
      heading(numbering:none)[Author Biographies]
      set text(size:8pt)
      set par(leading:2pt,spacing:3pt)
      show image:set image(width:1in,height:1.25in,fit:"contain")
      show figure.where(kind:image):set figure(numbering:none)
      show figure.where(kind:image):f=>align(left,f.body)
      s("biography")
      s("author-biographies")
    }else{
      notice([Author biographies are retained in the complete proof but are not part of MWTL letters.])
    }
  }
  if mode in ("submission","preview") and named and (has(s("marked-manuscript")) or has(s("response-to-reviewers")) or has(s("related-work"))){
    {
      set page(columns:1,margin:1in,numbering:none,header:none,footer:none)
      set text(size:12pt)
      set par(leading:3pt,spacing:6pt,first-line-indent:0pt,justify:false)
      if named and has(s("marked-manuscript")){pagebreak(weak:true);section("marked-manuscript",[Marked-up Manuscript])}
      if named and has(s("response-to-reviewers")){pagebreak(weak:true);section("response-to-reviewers",[Response to Reviewers])}
      if named and has(s("related-work")){pagebreak(weak:true);section("related-work",[Related Prior Work])}
    }
  }
}

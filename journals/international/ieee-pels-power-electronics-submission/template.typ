#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  let slots={
    let out=slots
    for (k,safe) in (("data-availability","data-availability-blind"),) {
      let v=slots.at(safe,default:none)
      if meta.is_blind {out.insert(k,v)}
      else if slots.at(k,default:none) in (none,[],[ ]) and v not in (none,[],[ ]) {out.insert(k,v)}
    }
    out
  }
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"",())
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
      if has(s("bibliography")){render-bib(s("bibliography"),size:8pt,leading:2pt,entry-spacing:2pt)}
      else{s("bib_manual")}
    }
  }
  let notice(t)=block(width:100%,above:5pt,below:4pt,text(style:"italic",t))
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:if g("paper_size",d:"letter")=="a4"{"a4"}else{"us-letter"},margin:(x:.65in,y:.7in),columns:2,numbering:none)
  set columns(gutter:.2in)
  set text(font:latin-serif,size:10pt,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:2pt,spacing:2pt,justify:true,first-line-indent:(amount:4.2mm,all:true))
  set heading(numbering:nums)
  show heading:set text(size:10pt,weight:"regular")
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
    }else if e!=none and e.func()==heading and e.supplement==[Appendix] and e.numbering==none and r.supplement==auto{
      link(r.target,[Appendix])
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
  let contains-note(c)={
    if c.func()==footnote{true}
    else if c.has("children"){c.children.any(contains-note)}
    else if c.has("body"){contains-note(c.body)}
    else{false}
  }
  show table: it=>if contains-note(it){
    context{
      let prior=counter(footnote).get().first()
      counter(footnote).update(0)
      {set footnote(numbering:"a");it}
      counter(footnote).update(prior)
    }
  }else{it}
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set table(inset:(x:3pt,y:3pt))
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:(amount:4.2mm,all:true),leading:1pt,spacing:1pt)
  if mode=="graphical-abstract"{
    set page(width:158.4pt,height:70.8pt,margin:0pt,columns:1,header:none,footer:none,numbering:none)
    if has(s("graphical-abstract")){
      context{
        let art=block(width:158.4pt,{
          show figure:f=>f.body
          s("graphical-abstract")
        })
        let ratio=calc.min(100%,70.8pt/measure(art,width:158.4pt).height*100%)
        align(center+horizon,scale(x:ratio,y:ratio,reflow:true,art))
      }
    }
    return
  }
  if mode=="review-summary"{
    set page(columns:1)
    if not named{notice([TPEL uses single-anonymous peer review. This anonymous checking copy omits the byline required for submission.])}
    if has(meta.title){align(center,text(size:18pt,meta.title))}
    if authors.len()>0{align(center,authors.map(a=>a.name).join(", "))}
    if has(s("review-summary")){heading(numbering:none)[Review Proposal];s("review-summary")}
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
  if has(meta.title) or authors.len()>0{
    place(top,scope:"parent",float:true,clearance:30pt,block(width:100%,{
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
      if has(meta.title){block(width:100%,below:10pt,align(center,text(size:24pt,meta.title)))}
      if authors.len()>0{
        block(width:100%,align(center,text(size:11pt,[
          #authors.map(a=>a.name).join(", ",last:" and ")
          #if has(g("member_grade")){[, #emph(g("member_grade"))]}
        ])))
      }
    }))
  }
  if named and (authors.any(a=>units(a).len()>0 or has(a.at("email",default:"")) or has(a.at("address",default:"")) or has(a.at("phone",default:"")) or a.at("corresponding",default:false)) or has(s("funding")) or has(g("paper_note")) or has(s("author-note")) or has(s("contact-details"))){
    footnote(numbering:n=>"",{
      if has(g("paper_note")){g("paper_note");parbreak()}
      if has(s("funding")){s("funding");parbreak()}
      if has(s("author-note")){s("author-note");parbreak()}
      if has(s("contact-details")){s("contact-details");parbreak()}
      for a in authors{
        let u=units(a)
        if u.len()>0 or has(a.at("email",default:"")) or has(a.at("address",default:"")) or has(a.at("phone",default:"")) or a.at("corresponding",default:false){
          [#a.name#if a.at("corresponding",default:false){[ (corresponding author)]}#if u.len()>0{[ is with #u.join("; ")]}#if has(a.at("address",default:"")){[, #a.address]}#if has(a.at("email",default:"")){[ (e-mail: #a.email)]}#if has(a.at("phone",default:"")){[; tel. #a.phone]}.]
          parbreak()
        }
      }
    })
    counter(footnote).update(0)
  }
  if not named and mode in ("main","final","preview"){
    notice(if meta.at("lang_code",default:"en")=="zh"{
      if meta.at("lang",default:"en") in ("zh-TW","zh-HK","zh-Hant"){[本期刊採單匿名評審，投稿須列作者姓名。此為匿名核對稿；投稿前請關閉匿名模式。]}
      else{[本期刊采用单匿名评审，投稿须列作者姓名。此为匿名核对稿；投稿前请关闭匿名模式。]}
    }else{[This journal requires author bylines in single-anonymous review. This anonymous checking copy omits that byline.]})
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
      if majors.len()==0{heading(level:1,[Appendix])}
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
  if named and mode in ("final","preview"){
    if has(s("biography")) or has(s("author-biographies")){
      {
        set text(size:8pt)
        set par(leading:2pt,spacing:3pt)
        show image:set image(width:1in,height:1.25in,fit:"contain")
        show figure.where(kind:image):f=>align(left,f.body)
        s("biography")
        s("author-biographies")
      }
    }
  }
  if mode in ("main","final"){
    if mode=="main" and named and (has(s("biography")) or has(s("author-biographies"))){notice([Author biographies are included in the final manuscript.])}
    if has(s("review-summary")){notice([The review proposal is supplied separately.])}
    if has(s("graphical-abstract")){
      notice([The graphical abstract image is supplied separately. Its accompanying caption and notes are below.])
      show figure.where(kind:image):f=>context {
        let p=oni-parts(f)
        if p==none {return f}
        if p.title!=none {block(width:100%)[Graphical abstract caption: #p.title]}
        if p.translated!=none {p.translated}
        if p.note!=none {p.note}
        p.footnotes
      }
      s("graphical-abstract")
    }
    if has(s("supplementary")){notice([Supplementary material: Not included in this submission.])}
  }else{
    if has(s("graphical-abstract")){pagebreak(weak:true);section("graphical-abstract",[Graphical Abstract])}
    if has(s("supplementary")){pagebreak(weak:true);section("supplementary",[Supplementary Material])}
    if has(s("review-summary")){pagebreak(weak:true);section("review-summary",[Review Proposal])}
  }
}

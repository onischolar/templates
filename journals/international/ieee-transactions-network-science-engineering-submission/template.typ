#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show:oni-academic-defaults
  let s(k)=slots.at(if (meta.is_blind) and k in ("data-availability",) {k+"-blind"} else {k},default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"",())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let section(k,t)={
    if has(s(k)){
      heading(numbering:none,t)
      s(k)
    }
  }
  let refs()={
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none)[References]
      render-bib(s("bibliography"),size:8pt,leading:1pt,entry-spacing:1pt)
    }
  }
  let notice(t)=block(width:100%,above:5pt,below:4pt,text(style:"italic",t))
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  let serif=("Palatino",)+latin-serif
  let sans=("Helvetica",)+latin-sans
  set page(width:567pt,height:774pt,
    margin:(left:36pt,right:30.25pt,top:59.75pt,bottom:18pt),
    columns:2,numbering:none,header:context{
      set text(font:sans,size:7pt)
      set par(first-line-indent:0pt)
      [#g("journal_name")#h(1fr)#counter(page).display("1")]
    })
  set columns(gutter:12pt)
  set text(font:serif,size:9.5pt,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:2pt,spacing:2pt,justify:true,first-line-indent:(amount:12pt,all:true))
  set heading(numbering:"1.1.1.1")
  show heading:set text(font:sans,size:9.5pt,weight:"regular")
  show heading:set block(width:100%,above:8pt,below:3pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set text(size:11.5pt,weight:"bold")
  show heading.where(level:1):set block(above:16pt,below:4pt)
  show heading.where(level:1):h=>smallcaps(h)
  show heading.where(level:2):set text(size:10pt,weight:"bold")
  show heading.where(level:2):set block(above:8pt,below:2pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic")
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
  show figure.where(kind:image):set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure(supplement:[TABLE],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top,separator:[: ])
  show figure.caption:set text(font:sans,size:8pt)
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
      show figure:f=>f.body
      align(center,s("graphical-abstract"))
    }
    return
  }
  let appendices(a)={
    let nodes=if a.has("children"){a.children}else{(a,)}
    let majors=nodes.filter(x=>x.func()==heading and x.depth==1)
    counter(heading).update(0)
    set heading(numbering:if majors.len()>0{"A.1"}else{none},supplement:[Appendix])
    show heading.where(level:1):h=>context{
      let n=counter(heading).at(h.location())
      block(width:100%,above:8pt,below:3pt,sticky:true,
        [Appendix #numbering("A",n.first())#if h.body not in ([],[Appendix]){[: #h.body]}])
    }
    if majors.len()==0{heading(numbering:none)[Appendix]}
    a
  }
  if mode=="supplement"{
    if g("appendix_placement",d:"main")=="supplement" and has(s("appendix")){appendices(s("appendix"))}
    section("supplementary",[Supplementary Material])
    refs()
    return
  }
  if has(meta.title) or authors.len()>0 or has(s("abstract")) or meta.keywords_list.len()>0{
    place(top,scope:"parent",float:true,clearance:18pt,block(width:100%,{
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
      set text(font:sans)
      if has(meta.title){block(width:100%,below:12pt,align(center,text(size:24pt,meta.title)))}
      if authors.len()>0{
        block(width:100%,below:10pt,align(center,text(size:11pt,[
          #authors.map(a=>a.name).join(", ",last:" and ")#if has(g("member_grade")){[, #emph(g("member_grade"))]}
        ])))
      }
      pad(x:20pt,{
        set text(size:8pt,weight:"bold",top-edge:.8em,bottom-edge:-.2em)
        set par(justify:true,leading:2pt,spacing:5pt)
        if has(s("abstract")){[Abstract—#s("abstract")];parbreak()}
        if meta.keywords_list.len()>0{[Index Terms—#meta.keywords_list.sorted(key: lower).join(", ")]}
      })
    }))
  }
  if named and (authors.any(a=>units(a).len()>0 or has(a.at("email",default:"")) or has(a.at("address",default:"")) or a.at("corresponding",default:false)) or has(g("paper_note")) or has(s("author-note")) or has(s("contact-details"))){
    footnote(numbering:n=>"",{
      if has(g("paper_note")){g("paper_note");parbreak()}
      if has(s("author-note")){s("author-note");parbreak()}
      if has(s("contact-details")){s("contact-details");parbreak()}
      for a in authors{
        let u=units(a)
        if u.len()>0 or has(a.at("email",default:"")) or has(a.at("address",default:"")) or a.at("corresponding",default:false){
          [• #a.name#if a.at("corresponding",default:false){[ (corresponding author)]}#if u.len()>0{[ is with #u.join("; ")]}#if has(a.at("address",default:"")){[, #a.address]}#if has(a.at("email",default:"")){[ (e-mail: #a.email)]}.]
          parbreak()
        }
      }
    })
    counter(footnote).update(0)
  }
  section("nomenclature",[Nomenclature])
  oni-run-in-headings(slots.at("body",default:[]),levels:(3,4))
  if has(s("appendix")){
    if g("appendix_placement",d:"main")=="main" {appendices(s("appendix"))}
    else if mode=="main" {notice([Appendices: Export separately using Document output → Appendices and supplementary material.])}
  }
  if (named and (has(s("acknowledgements")) or has(s("funding")))) or has(s("ai-declaration")){
    heading(numbering:none)[Acknowledgment]
    if named and has(s("acknowledgements")){s("acknowledgements")}
    if named and has(s("funding")){parbreak();s("funding")}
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
    }
  }
  if mode=="preview"{
    if g("appendix_placement",d:"main")=="supplement" and has(s("appendix")){pagebreak(weak:true);appendices(s("appendix"))}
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
  }else{
    if has(s("graphical-abstract")){notice([Graphical abstract: Not included in this submission — export Document output → Graphical abstract.])}
    if has(s("supplementary")){notice([Supplementary material: Not included in this manuscript — export Document output → Appendices and supplementary material.])}
  }
}

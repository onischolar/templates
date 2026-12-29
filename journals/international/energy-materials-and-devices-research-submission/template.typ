#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let title=meta.title
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let marks(a)=units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(",")
  set document(title:title,author:authors.map(a=>a.name))
  set page(width:215.9mm,height:285.04mm,margin:(top:14.82mm,bottom:17mm,left:19.05mm,right:19.05mm),numbering:"1",number-align:center)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt,justify:true)
  set heading(numbering:(..n)=>if n.pos().len()<=3{n.pos().map(str).join(".")})
  show heading:set text(weight:"bold",size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:10pt,below:6pt,sticky:true)
  show heading.where(level:4):set text(style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:5pt)
  show figure.caption:set figure.caption(separator:[ ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
  set table(inset:5pt,align:left+top,stroke:none)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
  show footnote.entry:set text(size:10pt)
  let first-title(size:14pt)=if has(title){block(width:100%,below:10pt,align(center,text(size:size,weight:"bold",title)))}
  let section(k,label,required:false)=if required or has(s(k)){
    heading(numbering:none,label)
    if has(s(k)){s(k);parbreak()}
  }
  let article-category()=block(width:100%,[#strong[Article Type:] #g("article_type",d:"Research Article")])
  let ident()=if named{
    set text(size:10pt)
    set par(justify:false,leading:7pt,spacing:5pt)
    if authors.len()>0{
      align(center,authors.map(a=>[#a.name#if has(marks(a)){super(marks(a))}#if a.at("corresponding",default:false){super("✉")}]).join([, ]))
      for (i,u) in orgs.enumerate(){block([#super(str(i+1)) #u])}
      for a in authors{
        if has(a.at("present_address",default:"")){block([Present address (#a.name): #a.present_address])}
        if has(a.at("note",default:"")){block([#a.name: #a.note])}
      }
      if has(s("equal-contribution")){block([† #s("equal-contribution")])}
      let contacts=authors.filter(a=>a.at("corresponding",default:false))
      if contacts.len()>0{
        block([*Address correspondence to* #contacts.map(a=>[#a.name#if has(a.at("email",default:"")){[, #a.email]}]).join([; ])])
      }
      for a in authors.filter(a=>has(a.at("orcid",default:""))){block([ORCID: #a.name, #a.orcid])}
      if has(s("contact-details")){s("contact-details")}
    }
  }
  let ai(blind:false)={
    heading(numbering:none)[Use of AI statement]
    let val=if blind{s("ai-declaration-blind")}else if has(s("ai-declaration")){s("ai-declaration")}else{s("ai-declaration-blind")}
    if has(val){val;parbreak()}else if g("ai_status")=="none"{[None.];parbreak()}else if blind and has(s("ai-declaration")){[A non-identifying declaration is required for the anonymous manuscript.];parbreak()}
  }
  let declarations()=if named{
    section("acknowledgements",[Acknowledgements],required:true)
    section("author-contributions",[Author contribution statement],required:true)
    section("data-availability",[Data availability],required:true)
    section("competing-interests",[Declaration of competing interest],required:true)
    section("funding",[Funding],required:true)
    ai()
  }
  let title-page()={article-category();first-title();ident();declarations()}
  let graph()={
    heading(numbering:none)[Graphical Abstract]
    first-title()
    if has(s("graphical-abstract")){
      show figure:f=>f.body
      align(center,s("graphical-abstract"))
    }
    if has(s("graphical-text")){s("graphical-text")}
  }
  let appendix()=if has(s("appendix")){
    let a=s("appendix")
    let ps=a.at("children",default:(a,))
    let cuts=range(ps.len()).filter(i=>ps.at(i).func()==heading and ps.at(i).depth==1)
    for i in range(calc.max(1,cuts.len())){
      let l=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:ps.len())}else{ps.len()}
      for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
      counter(heading).update((i,0))
      {
        set figure(numbering:n=>l+"."+str(n))
        set math.equation(numbering:n=>[(#(l+"."+str(n)))])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{l}else{l+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:10pt,below:6pt,sticky:true,strong([Appendix #l#if h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading[Appendix]}
        ps.slice(start,end).join()
      }
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:6pt)}else{s("bib_manual")}
  }
  let supplement()={
    heading(numbering:none)[Electronic Supplementary Material]
    first-title(size:18pt)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
    if mode!="complete"{s("supplementary-caption")}
    s("supplement")
  }
  let main()={
    if has(s("graphical-abstract")) or has(s("graphical-text")){graph();pagebreak(weak:true)}
    set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:7pt) if g("line_numbers",d:true)
    article-category()
    first-title()
    if named and mode!="complete"{
      ident()
      if ("acknowledgements","author-contributions","data-availability","competing-interests","funding").any(k=>has(s(k))){
        block(width:100%,text(size:10pt)[Acknowledgements and author declarations are supplied on the separate title page.])
      }
    }
    if has(s("abstract")){
      heading(numbering:none)[ABSTRACT]
      block(width:100%,inset:(left:3.14mm,right:3.10mm),s("abstract"))
    }
    if meta.keywords_list.len()>0{heading(numbering:none)[KEYWORDS];block(width:100%,inset:(left:3.14mm),meta.keywords_list.join("; "))}
    {
      s("body")
      s("figures")
      s("tables")
      appendix()
      ai(blind:not named)
      if has(s("supplement")) or has(s("supplementary-caption")){
        block(width:100%,above:6pt,[Supplementary material is supplied separately.])
        if has(s("supplementary-caption")){s("supplementary-caption")}
      }
      refs()
    }
  }
  let cover()={
    heading(numbering:none)[Cover letter]
    first-title()
    if named{ident();s("cover-letter")}
  }
  if mode=="title-page"{title-page()}
  else if mode=="main"{main()}
  else if mode=="graphical-abstract"{graph()}
  else if mode=="supplement"{supplement();refs()}
  else if mode=="cover"{cover()}
  else {
    title-page()
    pagebreak(weak:true)
    main()
    if has(s("supplement")){pagebreak(weak:true);supplement()}
    if named and has(s("cover-letter")){pagebreak(weak:true);cover()}
  }
}

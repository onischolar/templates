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
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let body-size=10pt
  let blue=rgb("#1901B7")
  let arial=("Arial",)+latin-sans
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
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
      if has(s("bibliography")){set text(font:arial);render-bib(s("bibliography"),size:8pt,leading:2pt,entry-spacing:2pt,hanging-indent:16pt)}
      else {s("bib_manual")}
    }
  }
  let notice(t)=block(width:100%,above:5pt,below:4pt,text(style:"italic",t))
  set document(title:if has(meta.title){meta.title}else{none},author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(width:7.8in,height:10.7in,margin:(x:39pt,top:26pt,bottom:26pt),columns:2,numbering:none,header:context {if has(g("running_title")){align(right,text(font:arial,size:7pt,g("running_title"))) }},footer:context {set text(font:arial,size:7pt);if has(g("volume_info")){g("volume_info")};h(1fr);counter(page).display("1")})
  set columns(gutter:14pt)
  set text(font:latin-serif,size:body-size,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:2.7pt,spacing:8pt,justify:true,first-line-indent:(amount:12pt,all:true))
  set heading(numbering:nums)
  show heading:set text(size:9pt,font:arial,weight:"bold")
  show heading:set block(width:100%,above:12pt,below:3pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):h=>{show regex("[a-z]+"):x=>upper(x.text);text(fill:blue,h)}
  show heading.where(level:2):set text(style:"italic",weight:"bold")
  show heading.where(level:3):set text(size:10pt,weight:"regular")
  show heading.where(level:4):set text(size:10pt,weight:"regular",style:"italic")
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
  show figure.caption:set text(size:8pt,font:arial,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  show figure.caption.where(kind:table):set align(left)
  show figure.caption.where(kind:table):set text(weight:"regular")
  show figure.caption.where(position:top):set block(sticky:true)
  show table:set text(size:8pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set table(inset:(x:3pt,y:3pt))
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:(amount:4.2mm,all:true),leading:1pt,spacing:1pt)
  if mode=="graphical-abstract"{
    set page(paper:"us-letter",columns:1,margin:1in,header:none,footer:none,numbering:none)
    if has(s("graphical-abstract")){set figure(numbering:none);align(center,s("graphical-abstract"))}
    return
  }
  if mode=="supplement"{
    set page(columns:1,header:none,footer:none)
    section("supplementary",[Supplementary Material])
    refs()
    return
  }
  let front()=block(width:100%,{
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    if named and has(g("paper_note")){align(center,text(size:7pt,font:arial,g("paper_note")))}
    if named and has(g("doi")){align(center,text(size:7pt,font:arial,[Digital Object Identifier #g("doi")]))}
    if has(meta.title){block(width:100%,above:20pt,below:18pt,align(center,text(size:20pt,font:arial,weight:"bold",fill:rgb("#0119B7"),meta.title)))}
    if authors.len()>0{
      block(width:100%,above:6pt,below:2pt,align(center,text(size:10pt,font:arial,weight:"bold",authors.map(a=>[
        #upper(a.name)#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if has(a.at("member_grade",default:"")){[ (#a.member_grade)]}
      ]).join(", ",last:" and "))))
      for (i,u) in orgs.enumerate(){align(center,text(size:7pt,font:arial,[#super(str(i+1))#u]))}
      for a in authors{
        if a.at("corresponding",default:false){align(center,text(size:7pt,[CORRESPONDING AUTHOR: #a.name#if has(a.at("email",default:"")){[ (e-mail: #a.email)]}.]))}
        else if has(a.at("email",default:"")){align(center,text(size:7pt,[#a.name (e-mail: #a.email)]))}
        if has(a.at("address",default:"")){align(center,text(size:7pt,[#a.name: #a.address]))}
      }
      if has(s("author-note")){text(size:7pt,s("author-note"))}
      if has(s("contact-details")){text(size:7pt,s("contact-details"))}
    }
    if named and has(s("funding")){block(width:100%,above:3pt,text(size:7pt,s("funding")))}
    if has(s("abstract")){block(width:100%,above:40pt,below:6pt,{set par(justify:true,leading:2pt,spacing:2pt);text(size:10pt,font:latin-serif,[#text(font:arial,weight:"bold",fill:blue,[ABSTRACT]) #s("abstract")])})}
    if meta.keywords_list.len()>0{block(width:100%,above:3pt,below:6pt,text(size:10pt,[#text(weight:"bold",fill:blue,[INDEX TERMS]) #meta.keywords_list.sorted(key:lower).join(", ")]))}
  })
  if has(meta.title) or authors.len()>0 or has(s("abstract")){place(top,scope:"parent",float:true,clearance:10pt,front())}
  section("nomenclature",[Nomenclature])
  slots.at("body",default:[])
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
      set text(size:8pt,font:latin-serif)
      set par(leading:2pt,spacing:3pt)
      show image:set image(width:2.5cm,height:3.2cm,fit:"contain")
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
    if has(s("graphical-abstract")){
      pagebreak(weak:true)
      heading(numbering:none)[Graphical Abstract]
      {
        show figure:set figure(numbering:none)
        s("graphical-abstract")
      }
    }
  }else{
    if has(s("graphical-abstract")){notice([Graphical abstract is submitted separately. Select Graphical abstract under Document output.])}
    if has(s("supplementary")){notice([Supporting material is submitted separately. Select Supplementary material under Document output.])}
  }
}

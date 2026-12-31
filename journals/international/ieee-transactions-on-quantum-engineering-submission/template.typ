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
  let blue=rgb("#00629b")
  let gray=rgb("#58595b")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let affs=authors.map(units).flatten().dedup()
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
  set page(width:8in,height:783pt,margin:(x:37pt,top:65pt,bottom:52pt),columns:2,numbering:none,
    header:context{
      block(width:100%,stroke:(bottom:.5pt),inset:(bottom:4pt),align(right,text(font:latin-sans,size:10pt,weight:"bold",fill:blue)[IEEE Transactions on Quantum Engineering]))
    },footer:context{
      set text(font:latin-sans,size:6pt)
      let n=counter(page).get().first()
      let v=if named and (has(g("volume")) or has(g("volume_year"))){[VOLUME #g("volume")#if has(g("volume")) and has(g("volume_year")){[, ]}#g("volume_year")]}
      grid(columns:(1fr,1fr),align:(left,right),if calc.odd(n){v}else{str(n)},if calc.odd(n){str(n)}else{v})
    })
  set columns(gutter:20pt)
  set text(font:latin-serif,size:10pt,top-edge:.8em,bottom-edge:0pt)
  set par(leading:4pt,spacing:4pt,justify:true,first-line-indent:(amount:10pt,all:false))
  set heading(numbering:nums)
  show heading:set text(font:latin-sans,size:9pt,weight:"regular")
  show heading:set block(width:100%,above:8pt,below:3pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2).or(heading.where(level:5).or(heading.where(level:6).or(heading.where(level:7).or(heading.where(level:8).or(heading.where(level:9))))))):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set text(weight:"bold",fill:blue)
  show heading.where(level:1): upper
  show heading.where(level:2):set text(weight:"bold",style:"italic",fill:gray)
  show heading.where(level:2): upper
  show heading.where(level:3):set text(fill:gray)
  show heading.where(level:3): upper
  show heading.where(level:4):set text(style:"italic",fill:gray)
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
  show figure.caption.where(kind:image):it=>context{
    set text(font:latin-sans,size:7pt,weight:"bold")
    align(left,[#if it.numbering!=none{text(fill:blue)[FIGURE #it.counter.display(it.numbering).]};#h(.7em)#it.body])
  }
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
  if mode=="cover-letter"{
    set page(columns:1,margin:1in,header:none,footer:none,numbering:none)
    set text(size:11pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:6pt,justify:false)
    if has(meta.title){block(width:100%,below:12pt,text(size:14pt,weight:"bold",meta.title))}
    if named and has(s("cover-letter")){s("cover-letter")}
    return
  }
  if mode=="supplement"{
    set page(columns:1,header:none,footer:none)
    if has(s("supplementary")){
      heading(numbering:none)[Supplementary Material]
      s("supplementary")
      refs()
    }
    return
  }
  let front={
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    if named and has(g("publication_history")){block(text(font:latin-sans,size:7pt,g("publication_history")))}
    if named and has(g("doi")){block(text(size:6pt,style:"italic")[Digital Object Identifier #link("https://doi.org/"+g("doi"),g("doi"))])}
    if has(meta.title){block(width:100%,above:16pt,below:12pt,text(font:latin-sans,size:22pt,weight:"bold",fill:blue,meta.title))}
    if authors.len()>0{
      let parts=authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(affs.position(x=>x==u)+1)).join(","))}])
      block(width:100%,text(font:latin-sans,size:10pt,weight:"bold",parts.join([, ],last:[, and ])))
      for (i,u) in affs.enumerate(){block(width:100%,text(size:7.5pt)[#super(str(i+1))#u])}
      let corres=authors.filter(a=>a.at("corresponding",default:false))
      if corres.len()>0{
        block(above:5pt,text(size:7.5pt)[Corresponding author#if corres.len()>1{[s]}: #corres.map(a=>[#a.name#if has(a.at("email",default:"")){[ (email: #a.email)]}]).join([; ])])
      }
      if has(g("member_grade")){block(text(size:7.5pt,g("member_grade")))}
      if has(g("paper_note")){block(text(size:8pt,g("paper_note")))}
      if has(s("author-note")){block(text(size:8pt,s("author-note")))}
      if has(s("contact-details")){block(text(size:8pt,s("contact-details")))}
      if has(s("funding")){block(text(size:8pt,s("funding")))}
    }
    if has(s("abstract")){
      block(width:433pt,above:20pt,below:10pt,{
        set par(justify:true,first-line-indent:0pt)
        [#text(font:latin-sans,weight:"bold",fill:blue)[ABSTRACT] #s("abstract")]
      })
    }
    if meta.keywords_list.len()>0{block(width:433pt,above:5pt,below:10pt,[#text(font:latin-sans,weight:"bold",fill:blue)[INDEX TERMS] #meta.keywords_list.sorted(key:lower).join(", ")])}
  }
  if has(meta.title) or authors.len()>0 or has(s("abstract")) or meta.keywords_list.len()>0{
    context{
      if measure(front,width:502pt).height>175mm{
        set page(columns:1)
        front
      }else{place(top,scope:"parent",float:true,clearance:15pt,block(width:100%,front))}
    }
  }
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
    if mode=="preview" or g("article_type",d:"regular") in ("regular","survey"){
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
    if has(s("graphical-abstract")){notice([Graphical abstract: Not included in this submission.])}
    if has(s("supplementary")){notice([Supplementary material: Not included in this manuscript.])}
    if named and has(s("cover-letter")){notice([Cover letter is a separate submission item.])}
  }
}

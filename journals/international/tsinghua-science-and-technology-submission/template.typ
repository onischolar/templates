#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let review-anonymous = meta.is_blind
  let slots = if review-anonymous {
    let result = slots
    for (original, safe) in (("data-availability", "data-availability-blind"),("ai-declaration","ai-declaration-blind"),("competing-interests","competing-interests-blind"),("author-contributions","author-contributions-blind")) {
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
  let small-size=9pt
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
      if has(s("bibliography")){render-bib(s("bibliography"),size:small-size,leading:3.8pt,entry-spacing:0pt)}else{s("bib_manual")}
    }
  }
  let notice(t)=block(width:100%,above:5pt,below:4pt,text(style:"italic",t))
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  show footnote.entry: it=>context {
    if not query(<tst-abstract-note>).any(m=>m.value==it.note.location()){it}
  }
  set page(width:216mm,height:285mm,margin:(top:27mm,bottom:23mm,left:21mm,right:21mm),columns:2,numbering:"1",number-align:top+right)
  set columns(gutter:5.5mm)
  set text(font:latin-serif,size:10pt,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:4pt,spacing:4pt,justify:true,first-line-indent:(amount:4.2mm,all:true))
  set heading(numbering:"1.1")
  show heading:set text(size:10.5pt,weight:"bold")
  show heading:set block(width:100%,above:8pt,below:4pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  set math.equation(numbering:"(1)")
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==math.equation and e.numbering!=none and r.supplement==auto{
      link(r.target,[Eq. #numbering(e.numbering,..counter(math.equation).at(e.location()))])
    }else if e!=none and e.func()==figure and e.kind==table and e.numbering!=none and r.supplement==auto{
      link(r.target,[Table #numbering(e.numbering,..counter(figure.where(kind:table)).at(e.location()))])
    }else{r}
  }
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:image):set figure.caption(separator:[. #h(.45em)])
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top,separator:[ #h(.5em)])
  show figure.caption:set text(size:small-size)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  show figure.caption.where(kind:table):set align(center)
  show figure.caption.where(position:top):set block(sticky:true)
  show table:set text(size:small-size)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set table(inset:(x:3pt,y:3pt))
  show footnote.entry:set text(size:small-size)
  show footnote.entry:set par(first-line-indent:(amount:4.2mm,all:true),leading:1pt,spacing:1pt)
  if mode=="cover-letter"{
    set page(columns:1,margin:1in,numbering:none)
    set text(size:11pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:6pt,justify:false)
    if has(meta.title){block(width:100%,below:12pt,text(size:14pt,weight:"bold",meta.title))}
    if named and has(s("cover-letter")){s("cover-letter")}
    return
  }
  if mode=="supplement"{
    set page(columns:1)
    set heading(numbering:"S1.1")
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    if has(s("supplementary")){
      heading(numbering:none)[Supplementary Material]
      s("supplementary")
      refs()
    }
    return
  }
  let title-page()={
    set page(paper:"a4",columns:1,margin:1in,numbering:"1")
    set text(size:12pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:6pt,justify:false)
    if has(meta.title){block(width:100%,below:12pt,text(size:16pt,weight:"bold",meta.title))}
    if named{
      for a in authors{
        strong(a.name)
        if a.at("corresponding",default:false){super("*")}
        parbreak()
        let u=units(a)
        if u.len()>0{block(emph(u.join("; ")))}
        for v in (a.at("address",default:""),a.at("email",default:""),a.at("present_address",default:""),a.at("orcid",default:""),a.at("note",default:"")){
          if has(v) and v not in u{block(v)}
        }
      }
      section("author-note",[Author Note])
      section("contact-details",[Contact Details])
      section("acknowledgements",[Acknowledgment])
      section("funding",[Funding])
      heading(numbering:none)[Author contributions]
      if has(s("author-contributions")){s("author-contributions")}
      heading(numbering:none)[Declaration of competing interest]
      if has(s("competing-interests")){s("competing-interests")}
      heading(numbering:none)[Availability of data and materials]
      if has(s("data-availability")){s("data-availability")}
      heading(numbering:none)[AI usage statement]
      if has(s("ai-declaration")){s("ai-declaration")}
      section("biography",[Author biography])
      section("author-biographies",[Author biographies])
    }
  }
  if mode=="title-page"{title-page();return}
  if has(meta.title) or authors.len()>0{
    place(top,scope:"parent",float:true,clearance:30pt,block(width:100%,{
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
      align(right,text(size:10pt,g("article_type",d:"Research Article")))
      if has(meta.title){block(width:100%,below:10pt,text(font:latin-serif,size:15pt,weight:"bold",meta.title))}
      if authors.len()>0{
        block(width:100%,text(font:latin-serif,size:10.5pt,weight:"bold",authors.map(a=>a.name).join(", ",last:" and ")))
      }
    }))
  }
  if named{
    let details=authors.filter(a=>units(a).len()>0 or has(a.at("email",default:"")) or has(a.at("address",default:"")) or has(a.at("present_address",default:"")) or has(a.at("note",default:"")) or has(a.at("orcid",default:"")))
    if details.len()>0 or has(s("author-note")) or has(s("contact-details")){
      block(width:100%,{
        set par(first-line-indent:0pt,leading:2pt,spacing:3pt)
        for a in details{
          let u=units(a)
          [#strong(a.name)#if u.len()>0{[: #u.join("; ")]}]
          for v in (a.at("address",default:""),a.at("email",default:""),a.at("orcid",default:""),a.at("present_address",default:""),a.at("note",default:"")){if has(v) and v not in u{[; #v]}}
          parbreak()
        }
        if has(s("author-note")){s("author-note");parbreak()}
        if has(s("contact-details")){s("contact-details");parbreak()}
      })
    }
  }
  if has(s("abstract")){
    block(width:100%,above:3pt,below:6pt,{
      set par(first-line-indent:(amount:4.2mm,all:true))
      let abstract-text={
        if mode=="main"{
          show parbreak: _=>[ ]
          show figure.where(kind:image): _=>pdf.artifact(text(weight:"regular")[(Figure not permitted in abstract; retained in complete proof.)])
          show figure.where(kind:table): _=>pdf.artifact(text(weight:"regular")[(Table not permitted in abstract; retained in complete proof.)])
          show table: _=>pdf.artifact(text(weight:"regular")[(Table not permitted in abstract; retained in complete proof.)])
          show footnote:f=>context {
            [#metadata(f.location())<tst-abstract-note>]
            text(weight:"regular")[ (Footnote not permitted in abstract; retained in complete proof.)]
          }
          show link: it=>if repr(it.dest).starts-with("<oni-ref-"){text(weight:"regular")[(Reference not permitted in abstract; retained in complete proof.)]}else{it}
          show regex("\\[\\d+(?:(?:,|–|-)\\s*\\d+)*(?:,\\s*(?:p|pp)\\.\\s*\\d+(?:–\\d+)?)?\\]"): _=>text(weight:"regular")[(Numbered reference-like text retained in complete proof.)]
          s("abstract")
        }else{s("abstract")}
      }
      text(font:latin-serif,size:10pt,[#text(weight:"bold")[Abstract] #h(.5em)#abstract-text])
    })
  }
  if mode=="main"{counter(footnote).update(0)}
  if meta.keywords_list.len()>0{
    block(width:100%,below:6pt,text(font:latin-serif,size:10pt,[#text(weight:"bold")[Keywords] #h(.5em)#meta.keywords_list.join(", ")]))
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
        block(width:100%,above:8pt,below:3pt,sticky:true,[
          Appendix#if multiple{[ #numbering("A",n.first())]}
          #if h.body not in ([],[Appendix]){[. ];h.body}
        ])
      }
      if majors.len()==0{block(width:100%,above:8pt,below:3pt,sticky:true,[Appendix])}
      let groups=()
      let current=()
      for n in nodes{
        if n.func()==heading and n.depth==1 and current.len()>0{
          groups.push(current)
          current=()
        }
        current.push(n)
      }
      if current.len()>0{groups.push(current)}
      let number=0
      for group in groups{
        if group.first().func()==heading and group.first().depth==1{number+=1}
        let letter=numbering("A",calc.max(1,number))
        counter(math.equation).update(0)
        {
          set math.equation(numbering:i=>[(#letter#i)])
          group.join()
        }
      }
    }
  }
  if named{
    if has(s("acknowledgements")) or has(s("funding")){
      heading(numbering:none)[Acknowledgment]
      if has(s("acknowledgements")){s("acknowledgements")}
      if has(s("funding")){parbreak();s("funding")}
    }
    heading(numbering:none)[Author contributions]
    if has(s("author-contributions")){s("author-contributions")}
    heading(numbering:none)[Availability of data and materials]
    if has(s("data-availability")){s("data-availability")}
    heading(numbering:none)[AI usage statement]
    if has(s("ai-declaration")){s("ai-declaration")}
  }else{
    section("data-availability",[Availability of data and materials])
    section("author-contributions",[Author contributions])
    section("ai-declaration",[AI usage statement])
  }
  heading(numbering:none)[Declaration of competing interest]
  if has(s("competing-interests")){s("competing-interests")}
  if has(s("supplementary-material-description")) or has(s("supplementary")){
    heading(numbering:none)[Electronic Supplementary Material]
    if has(s("supplementary-material-description")){s("supplementary-material-description")}
    if has(s("supplementary")){notice([Supporting material is supplied separately.])}
  }
  refs()
  if named and (has(s("biography")) or has(s("author-biographies"))){
    {
      heading(numbering:none)[Author biography]
      set text(size:small-size)
      set par(leading:2pt,spacing:3pt)
      show image:set image(width:1in,height:1.25in,fit:"contain")
      show figure.where(kind:image):set figure(numbering:none)
      show figure.where(kind:image):f=>align(left,f.body)
      s("biography")
      s("author-biographies")
    }
  }
  if mode=="preview"{
    if has(s("supplementary")){pagebreak(weak:true);section("supplementary",[Supplementary Material])}
    if named and has(s("cover-letter")){pagebreak(weak:true);section("cover-letter",[Cover Letter])}
  }else{
    if named and has(s("cover-letter")){notice([Cover letter is a separate submission item.])}
  }
}

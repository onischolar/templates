#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let review-anonymous = meta.is_blind
  let slots = if review-anonymous {
    let result = slots
    for (original, safe) in (("data-availability", "data-availability-blind"),("ai-declaration","ai-declaration-blind")) {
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
  let post=g("post_conference",d:false)
  let review=g("submission_stage",d:"review")=="review"
  let front-font=latin-sans
  let accent=black
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let native-notes(a)=((a.at("present_address",default:""),"Present address"),(a.at("note",default:""),"Author note")).filter(((v,_))=>has(v))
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
  show footnote.entry: it=>context {
    if not query(<tie-table-note>).any(m=>m.value.loc==it.note.location()){it}
  }
  let table-with-notes(body,id,note:none)={
    counter("tie-table-note").update(0)
    context {
      {
        show footnote:f=>{
          counter("tie-table-note").step()
          context{
            let mark=numbering("a",counter("tie-table-note").get().first())
            [#super(mark)#metadata((id:id,mark:mark,loc:f.location(),body:f.body))<tie-table-note>]
          }
        }
        body
      }
      if note!=none{block(note)}
      for item in query(<tie-table-note>).filter(m=>m.value.id==id){block(width:100%,above:4pt,text(size:8pt,[#super(item.value.mark) #item.value.body]))}
    }
  }
  set page(paper:"us-letter",margin:if post{(left:49pt,right:49pt,top:54pt,bottom:49pt)}else{(left:46.8pt,right:44.3pt,top:56pt,bottom:46.8pt)},columns:2,numbering:none,header-ascent:24pt,header:align(left,text(font:latin-sans,size:7pt,[IEEE TRANSACTIONS ON INDUSTRIAL ELECTRONICS])))
  set columns(gutter:12pt)
  set text(font:latin-serif,size:10pt,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:2pt,spacing:2pt,justify:true,first-line-indent:(amount:4.2mm,all:true))
  set heading(numbering:nums)
  show heading:set text(size:10pt,weight:"regular")
  show heading:set block(width:100%,above:8pt,below:3pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2).or(heading.where(level:5).or(heading.where(level:6).or(heading.where(level:7).or(heading.where(level:8).or(heading.where(level:9))))))):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):h=>align(center,text(font:latin-sans,smallcaps(h)))
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:2):set text(font:latin-sans)
  show heading.where(level:3):it=>context {let htext=emph[#if it.numbering!=none{numbering(it.numbering,..counter(heading).at(it.location()))} #it.body:];[#h(4.2mm)#text(font:latin-sans,size:10pt,htext)#h(.35em)]}
  show heading.where(level:4):it=>context {let htext=emph[#if it.numbering!=none{numbering(it.numbering,..counter(heading).at(it.location()))} #it.body:];[#h(4.2mm)#text(font:latin-sans,size:10pt,htext)#h(.35em)]}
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
  show figure.caption:set text(font:latin-sans)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  show figure.caption.where(kind:table):set align(center)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.where(kind:table):f=>context{
    let p=oni-parts(f)
    if p==none{return f}
    let body=table-with-notes(p.body,f.location(),note:p.note)
    let whole=block({set par(first-line-indent:0pt); oni-figure-layout((..p,body:body,note:none,footnotes:none))})
    if f.placement==none{whole}else{place(f.placement,scope:f.scope,float:true,whole)}
  }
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
    set page(columns:1,margin:1in,numbering:none,header:none)
    set text(size:11pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:6pt,justify:false)
    if has(meta.title){block(width:100%,below:12pt,text(size:14pt,weight:"bold",meta.title))}
    if named and has(s("cover-letter")){s("cover-letter")}
    return
  }
  if mode=="response-to-reviewers"{
    set page(columns:1,margin:1in,numbering:"1")
    set text(size:11pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:6pt,justify:false)
    heading(numbering:none)[Response to Reviewers]
    if has(meta.title){block(width:100%,below:12pt,text(weight:"bold",meta.title))}
    if has(s("response-to-reviewers")){s("response-to-reviewers");refs()}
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
      if has(meta.title){block(width:100%,below:10pt,align(center,text(font:front-font,fill:accent,size:24pt,meta.title)))}
      if authors.len()>0{
        block(width:100%,align(center,text(font:front-font,size:11pt,[
          #authors.map(a=>a.name).join(", ",last:" and ")#if has(g("member_grade")){[, #emph(g("member_grade"))]}
        ])))
      }
      if post and review{block(width:100%,above:12pt,align(center,text(font:latin-sans,weight:"bold",size:12pt,[Post Conference Paper])))}
    }))
  }
  if named and (authors.any(a=>units(a).len()>0 or has(a.at("email",default:"")) or native-notes(a).len()>0) or has(s("funding")) or has(g("paper_note")) or has(s("author-note")) or has(s("contact-details"))){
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
        for (v,label) in native-notes(a){[#a.name — #label: #v];parbreak()}
      }
      if has(s("funding")){s("funding");parbreak()}
    })
    counter(footnote).update(0)
  }
  if has(s("abstract")){
    block(width:100%,above:3pt,below:6pt,{
      set par(first-line-indent:(amount:4.2mm,all:true))
      let content={
        if mode!="preview"{
          show link: it=>if repr(it.dest).starts-with("<oni-ref-"){[(Reference not permitted in abstract; retained in complete proof.)]}else{it}
          show regex("\\[\\d+(?:(?:,|–|-)\\s*\\d+)*(?:,\\s*(?:p|pp)\\.\\s*\\d+(?:–\\d+)?)?\\]"): _=>text(weight:"regular")[(Numbered reference-like text retained in complete proof.)]
          s("abstract")
        }else{s("abstract")}
      }
      text(font:front-font,size:9pt,weight:"bold",[#emph[Abstract]—#content])
    })
  }
  if meta.keywords_list.len()>0{
    block(width:100%,below:6pt,text(font:front-font,size:9pt,weight:"bold",[#emph[Index Terms]—#meta.keywords_list.sorted(key: lower).join(", ")]))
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
      notice([Author biographies and photographs are not permitted in letters; retained in the complete proof.])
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
    if has(s("response-to-reviewers")){pagebreak(weak:true);section("response-to-reviewers",[Response to Reviewers])}
  }else{
    if has(s("graphical-abstract")){notice([Graphical abstract: Not included in this submission.])}
    if has(s("supplementary")){notice([Supplementary material: Not included in this manuscript.])}
    if named and has(s("cover-letter")){notice([Cover letter is a separate submission item.])}
    if has(s("response-to-reviewers")){notice([Response to Reviewers is a separate submission file.])}
  }
}

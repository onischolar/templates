#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(x)=x not in (none,"",[],[ ],())
  let out=m("output",default:"manuscript")
  let complete=out=="complete"
  let ee=m("journal_profile",default:"general")=="energy-environment"
  let spo=m("journal_profile",default:"general")=="sports-coaching"
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  let lead=8.7pt
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,lang:"en",region:"GB",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:lead+10pt,below:lead)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set table(align:left+top,inset:(x:5pt,y:4.35pt))
  show table.cell:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set footnote.entry(separator:none) if out=="figures"
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%)
  let field(l,v,level:1)=if has(v){heading(numbering:none,level:level,l);v;parbreak()}
  let pair(l,v)=if has(v){[*#l:* #v];parbreak()}
  let priv(k)=s(if named{k}else{k+"-blind"})
  let title()={
    if has(meta.title){block(width:100%,sticky:true,text(size:16pt,weight:"bold",meta.title))}
    if named{
      for (i,a) in authors.enumerate(){
        if i>0{[, ]}
        a.name
        let us=units(a).map(u=>str(orgs.position(x=>x==u)+1))
        if us.len()>0{super(us.join(","))}
        if a.at("corresponding",default:false){super("*")}
      }
      parbreak()
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      let ca=authors.filter(a=>a.at("corresponding",default:false))
      if spo and ca.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));ca=e.slice(0,calc.min(1,e.len()))}
      for a in ca{
        pair([Corresponding author],a.name)
        pair([Email],a.at("email",default:""))
      }
      pair([Postal address],m("correspondence_address"))
      pair([Telephone],m("correspondence_phone"))
      pair([Fax],m("correspondence_fax"))
      if has(s("contact-details")){s("contact-details");parbreak()}
      pair([Present address],m("present_address"))
      if ee{for a in authors{if has(a.at("present_address",default:"")){pair([Present address],[#a.name — #a.present_address])}}}
    }
  }
    let abstract()={
    if has(s("abstract")){heading(numbering:none)[Abstract];s("abstract");parbreak()}
    if not spo or named{pair([Trial registration],s("trial-registration"))}
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
  }
  let body-content()={
    if ee{set heading(numbering:"1.1");s("body")}else if spo{
      let b=s("body")
      let nodes=if has(b){b.at("children",default:(b,))}else{()}
      let at=nodes.position(x=>x.func()==heading and x.depth==1 and lower(number-text(x.body)) in ("methods","materials and methods","methodology"))
      if at!=none and has(priv("ethics")){nodes.slice(0,at+1).join();pair([Ethical approval],priv("ethics"));nodes.slice(at+1).join()}else{b}
    }else{s("body")}
    s("tables");s("figures");field([Additional figure legends],s("figure-legends"))
  }
  let statements()={
    if named{
      field([Acknowledgements],s("acknowledgements"))
      field([Author Contributions],s("author-contributions"))
    }
    heading(numbering:none)[Statements and Declarations]
    let rows=(("ethics",[Ethical considerations]),("consent",[Consent to participate]),("consent-publication",[Consent for publication]),("competing-interests",[Declaration of conflicting interest]),("funding",[Funding]),("data-availability",[Data availability]))
    for (k,l) in rows{
      heading(numbering:none,level:2,l)
      if has(priv(k)){priv(k)}
      else if ee and named and k=="competing-interests"{
        if m("no_competing_interests",default:false){[The author(s) declared no potential conflicts of interest with respect to the research, authorship, and/or publication of this article.]}
      }else if ee and named and k=="funding"{
        if m("no_funding",default:false){[No funding was received.]}
      }else{[Not applicable]}
      parbreak()
    }
    field([AI disclosure],priv("ai-declaration"),level:2)
  }
  let capture(content,source-only:false)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      if p!=none{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        pdf.artifact([#metadata((n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<burns-art>])
        if not source-only{block(width:100%,above:6pt,below:6pt,[#f.supplement #n artwork supplied separately.])}
      }
    }
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show figure.where(kind:table):none
      show table:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<burns-source-note>])}
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context if out!="figures" or not query(<burns-source-note>).any(m=>m.value==e.note.location()){e}
  let replay(legends:false)=context{
    for (i,p) in query(<burns-art>).map(m=>m.value).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      if not legends{align(center,p.body)}
      block(width:100%,above:lead,below:4pt,sticky:true,[*#p.supplement #p.n.* #p.title])
      if p.translated!=none{block(p.translated)}
      if p.note!=none{block(p.note)}
      p.footnotes
    }
  }
  let references()=if has(s("bibliography")){heading(numbering:none)[References];render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context block(width:100%,sticky:true,[Appendix #numbering("A",counter(heading).at(h.location()).first()). #h.body])
    let a=s("appendix")
    let items=a.at("children",default:(a,))
    let cuts=items.enumerate().filter(((i,x))=>x.func()==heading and x.depth==1).map(((i,x))=>i)
    let starts=if cuts.len()==0{(0,)}else{cuts}
    if cuts.len()>0 and cuts.first()>0{items.slice(0,cuts.first()).join()}
    for (i,from) in starts.enumerate(){
      let to=starts.at(i+1,default:items.len())
      let letter=numbering("A",i+1)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      set figure(numbering:n=>letter+"."+str(n))
      set math.equation(numbering:n=>[(#(letter+"."+str(n)))])
      if items.at(from).func()!=heading or items.at(from).depth!=1{heading[Additional material]}
      items.slice(from,to).join()
    }
  }
  let supplement()=if has(s("supplement")){
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    set figure(numbering:"S1")
    field([Supplementary material],s("supplement"))
  }
  if out=="title"{title();if ee and named{statements()}}
  else if out=="cover"{heading(numbering:none)[Cover letter];if named{if ee{pair([Manuscript word count],m("manuscript_word_count"))};s("cover-letter")}}
  else if out=="figures"{capture({s("body");s("tables");s("figures");appendix()},source-only:true);replay();if has(s("figure-legends")){s("figure-legends")}}
  else if out=="supplement"{supplement();references()}
  else{
    title()
    abstract()
    body-content()
    if not ee or named or complete{statements()}
    if not complete and has(s("supplement")){[Supplementary material is supplied separately.];parbreak()}
    references()
    appendix()
    if complete{
      if has(s("supplement")){pagebreak(weak:true);supplement()}
      if named and has(s("cover-letter")){pagebreak(weak:true);if ee{heading(numbering:none)[Cover letter];pair([Manuscript word count],m("manuscript_word_count"));s("cover-letter")}else{field([Cover letter],s("cover-letter"))}}
    }
  }
}

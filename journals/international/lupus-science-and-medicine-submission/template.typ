#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=m("document_mode",default:"main")
  let article=m("article_type",default:"research")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:lead+6pt,below:lead,sticky:true)
  show heading.where(level:1):h=>upper(h)
  show heading.where(level:3):set text(weight:"regular")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set text(weight:"regular",style:"italic")
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true,below:4pt)
  show figure:set block(above:10pt,below:10pt)
  set table(inset:4pt,align:left+top)
  show table.cell:set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
  set footnote.entry(separator:none) if mode=="figures"
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:5pt,spacing:5pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:e=>context if mode!="figures" or not query(<lsm-source-note>).any(m=>m.value==e.note.location()){e}
  let field(label,v)=if has(v){parbreak();[#strong(label) #v];parbreak()}
  let part(label,v,level:1)=if has(v){
    if not v.at("children",default:(v,)).any(e=>e.func()==heading and e.body==label){heading(level:level,numbering:none,label)}
    v;parbreak()
  }
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:14pt,weight:"bold",meta.title))}
  let title-block()={
    title()
    field([Article type:], (research:"Original research",systematic:"Systematic review",short:"Short report",protocol:"Protocol",letter:"Letter",other:"Other").at(article))
    if named{
      authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}]).join([, ]);parbreak()
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{c=authors.filter(a=>has(a.at("email",default:""))).slice(0,calc.min(1,authors.filter(a=>has(a.at("email",default:""))).len()))}
      for a in c{field([Corresponding author:],a.name);field([Email:],a.at("email",default:""));field([ORCID:],a.at("orcid",default:""))}
      field([Correspondence address:],m("correspondence_address"))
      field([Collaborative group:],m("group_author"))
    }
    field([Text word count:],m("word_count"))
    field([Abstract word count:],m("abstract_word_count"))
  }
  let abstract-block()={
    let parts=if article=="protocol"{((("abstract-introduction","abstract-background","abstract-objective"),[Introduction]),(("abstract-methods-and-analysis","abstract-methods"),[Methods and analysis]),(("abstract-ethics","abstract-results","abstract-conclusions","abstract-conclusion"),[Ethics and dissemination]))}else{((("abstract-objective","abstract-introduction","abstract-background"),[Objective]),(("abstract-methods","abstract-methods-and-analysis"),[Methods]),(("abstract-results",),[Results]),(("abstract-conclusions","abstract-conclusion","abstract-ethics"),[Conclusions]))}
    let present=has(s("abstract")) or parts.any(p=>p.first().any(k=>has(s(k))))
    if present and (article!="letter" or mode=="complete"){
      heading(numbering:none)[Abstract]
      if article=="other"{s("abstract");parbreak();for (ks,l) in parts{field([#l:],ks.map(s).filter(has).join([ ]))}}
      else{
        if has(s("abstract")){s("abstract");parbreak()}
        for (ks,l) in parts{field([#l:],ks.map(s).filter(has).join([ ]))}
      }
      field([Registration:],m("trial_registration"))
    }else if present{[Letters do not include a formal abstract. The complete review copy retains this text.];parbreak()}
    if not present or (article=="letter" and mode!="complete"){field([Registration:],m("trial_registration"))}
    if meta.keywords_list.len()>0{
      if article!="letter" or mode=="complete"{field([Keywords:],meta.keywords_list.join("; "))}
      else{[Keywords are retained in the complete review copy.];parbreak()}
    }
    if article!="letter" or mode=="complete"{
      for (k,l) in (("key-known",[What is already known on this topic]),("key-adds",[What this study adds]),("key-implications",[How this study might affect research, practice or policy])){part(l,s(k),level:2)}
    }else if ("key-known","key-adds","key-implications").any(k=>has(s(k))){[Key messages are retained in the complete review copy.];parbreak()}
  }
  let body()={
    let defs=(("introduction",[Introduction]),("methods",if article=="protocol"{[Methods and analysis]}else{[Methods]}),("results",[Results]),("discussion",[Discussion]),("conclusions",[Conclusions]))
    let d=s("body")
    let nodes=if has(d){d.at("children",default:(d,))}else{()}
    let section(e)=if e.func()==heading and e.depth==1 {
      defs.position(v=>lower(number-text(v.last()))==lower(number-text(e.body)) or (v.first()=="methods" and lower(number-text(e.body)) in ("methods","materials and methods","methods and analysis")))
    }else{none}
    let existing=nodes.map(section).filter(x=>x!=none)
    let done=()
    let emit(i,head:false)={
      let k=defs.at(i).first()
      let content=s(k)
      let ppi=if k=="methods"{safe("patient-public-involvement")}else{none}
      if has(content) or has(ppi){
        if head{heading(numbering:none,defs.at(i).last())}
        content;parbreak()
        if has(ppi){part([Patient and public involvement],ppi,level:2)}
      }
    }
    for e in nodes{
      let i=section(e)
      if i!=none{for j in range(i){if j not in existing and j not in done{emit(j,head:true);done.push(j)}};e;if i not in done{emit(i);done.push(i)}}
      else{e}
    }
    for i in range(defs.len()){if i not in done{emit(i,head:true)}}
    if article=="protocol" or has(s("ethics-dissemination")){part([Ethics and dissemination],s("ethics-dissemination"))}
    part([Trial acronym glossary],s("trial-acronyms"))
  }
  let statements()={
    if named{
      part([Acknowledgements],s("acknowledgements"))
      part([Funding],s("funding"))
      part([Author contributions],s("author-contributions"))
      field([CRediT:],s("credit"))
    }
    for (k,l) in (("competing-interests",[Competing interests]),("ethics",[Ethics approval]),("consent",[Informed consent]),("consent-publication",[Consent for publication]),("data-availability",[Data availability statement]),("ai-disclosure",[AI disclosure])){part(l,safe(k))}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
    else{s("bib_manual")}
  }
  let capture(doc,only:false)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((n:n,supplement:f.supplement,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes,alt:f.alt))<lsm-figure>])
      if not only{block(width:100%,above:6pt,below:6pt,align(left,[#f.supplement #if n!=none{n} is supplied separately.]))}
    }
    if only{
      set heading(outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,table):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<lsm-source-note>])}
      show figure.where(kind:table):none
      doc
    }else{doc}
  }
  let replay(graphics:false)=context{
    let items=query(<lsm-figure>).map(v=>v.value)
    for (i,p) in items.enumerate(){
      if graphics and i>0{pagebreak(weak:true)}
      if graphics{
        let alternative=if has(p.alt){p.alt}else if has(p.title){number-text(p.title)}else{"Separate figure"}
        show image.where(alt:none):set image(alt:alternative)
        figure(p.body,numbering:none,caption:none,alt:alternative)
      }
      if p.title!=none or p.n!=none{block(width:100%,above:8pt,[*#p.supplement #p.n.* #p.title])}
      if not graphics and p.body.func()==grid{
        show image:none
        show figure.where(kind:"oni-subfigure"):set figure(alt:"Separate figure panel legend")
        p.body
      }
      if p.translated!=none{block(p.translated)}
      if p.note!=none{block(p.note)}
      p.footnotes
    }
  }
  let appendices()=if has(s("appendix")){
    let doc=s("appendix")
    let nodes=doc.at("children",default:(doc,))
    counter(heading).update(0)
    for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)){c.update(0)}
    set heading(numbering:"A.1",supplement:[Appendix])
    let arm=0
    if not nodes.any(e=>e.func()==heading and e.depth==1){heading[Additional material]}
    for el in nodes{
      if el.func()==heading and el.depth==1{
        arm+=1
        for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)){c.update(0)}
        el
      }else{
        let n=calc.max(arm,1)
        set figure(numbering:i=>numbering("A1",n,i))
        set math.equation(numbering:i=>[(#numbering("A1",n,i))])
        el
      }
    }
  }
  let supplements(include-appendix:true)={
    if include-appendix{appendices()}
    part([Supplementary material],s("supplementary"))
    part([Supplementary references],s("supplementary-references"))
  }
  let paragraphs(c,art:false)=if not has(c){()}else{c.at("children",default:(c,)).fold(([],),(out,el)=>if el.func()==parbreak{out+([],)}else if art and ((el.has("child") and el.child.func()==(context none).func()) or el.func() in (figure,table)){out.slice(0,-1)+(out.last()+el,[],)}else{out.slice(0,-1)+(out.last()+el,)}).filter(c=>c!=[])}
  let references(c)={
    if c.func()==ref{return (c.target,)}
    let cs=c.at("children",default:())
    if c.has("body"){cs.push(c.body)}
    if c.has("child"){cs.push(c.child)}
    cs.map(references).flatten()
  }
  let table-chunk(i,c)={
    show figure.where(kind:table):f=>[#if f.has("label"){pdf.artifact([#metadata((i,f.label))<lsm-table-position>])}#f]
    c;parbreak()
  }
  let place-tables(c)=context{
    let chunks=if has(s("tables")){paragraphs(s("tables"),art:true).enumerate().map(((i,c))=>table-chunk(i,c))}else{()}
    let labels=query(<lsm-table-position>).map(m=>m.value)
    let used=()
    for paragraph in paragraphs(c){
      paragraph;parbreak()
      let next=references(paragraph).map(t=>labels.filter(m=>m.last()==t).map(m=>m.first()).dedup().filter(i=>labels.filter(m=>m.last()==t).map(m=>m.first()).dedup().len()==1)).flatten().dedup().filter(i=>i not in used)
      for i in next{chunks.at(i)}
      used+=next
    }
    for (i,chunk) in chunks.enumerate().filter(((i,c))=>i not in used){chunk}
  }
  let document-body()={place-tables(body());s("figures")}
  if mode=="title"{title-block()}
  else if mode=="cover"{title();if named{part([Cover letter],s("cover-letter"))}}
  else if mode=="figures"{pdf.artifact(capture({document-body();appendices()},only:true));replay(graphics:true);s("figure-legends")}
  else if mode=="supplement"{title();supplements();refs()}
  else{
    title-block()
    if has(s("body")) or has(s("abstract")){pagebreak(weak:true)}
    abstract-block()
    if mode=="main"{capture({document-body();appendices()})}else{document-body();appendices()}
    statements()
    refs()
    if mode=="main"{
      context if query(<lsm-figure>).len()>0 or has(s("figure-legends")){
        pagebreak(weak:true);heading(numbering:none)[Figure legends];replay();s("figure-legends")
      }
    }else{part([Figure legends],s("figure-legends"))}
    if mode=="complete"{
      if ("supplementary","supplementary-references").any(k=>has(s(k))){pagebreak(weak:true);supplements(include-appendix:false)}
      if named and has(s("cover-letter")){pagebreak(weak:true);part([Cover letter],s("cover-letter"))}
    }else{
      if has(s("supplementary")) or has(s("supplementary-references")){[Supplementary material is supplied separately.];parbreak()}
      if named and has(s("cover-letter")){[The cover letter is supplied separately.];parbreak()}
    }
  }
}

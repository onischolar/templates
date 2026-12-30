#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(table-align:left)
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("document_mode",d:"main")
  let lead=15.6pt
  let safe(k)=s(if named{k}else{k+"-blind"})
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  set table(inset:(x:5pt,y:7.8pt),align:left+top)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  set figure.caption(separator:[. ])
  show footnote.entry:e=>context if not query(<afm-table-note>).any(x=>x.value.loc==e.note.location()) and not query(<afm-source-note>).any(x=>x.value==e.note.location()){e}
  set footnote.entry(separator:none)
  let field(label,v)=if has(v){[*#label:* #v];parbreak()}
  let part(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let title()=block(width:100%,below:lead,sticky:true,strong(meta.title))
  let signatures()=if named{
    if authors.len()>0{authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}#if has(a.at("present_address",default:"")){[ ]}]).join([, ]);parbreak()}
    for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
    for a in authors {
      if has(a.at("email",default:"")){field([Email (#a.name)],a.email)}
      if has(a.at("present_address",default:"")){field([Present address (#a.name)],a.present_address)}
    }
    for a in authors.filter(a=>a.at("corresponding",default:false)){field([Corresponding author],a.name)}
    field([Correspondence address],m("correspondence_address"));field([Telephone],m("correspondence_phone"))

  }
  let details()={
    title();signatures()
    if named{field([Author degrees],m("author_degrees"));field([Fax],m("correspondence_fax"));if has(s("prior-presentation")){field([Prior presentation],s("prior-presentation"))}}
    if has(safe("funding")){field([Support],safe("funding"))}
    field([Word count],m("word_count"));field([Tables],m("table_count"));field([Figures],m("figure_count"));field([Appendixes],m("appendix_count"))
  }
  let abstract()={
    let pairs=(("abstract-purpose",[Purpose]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
    if has(s("abstract")) or pairs.any(p=>has(s(p.first()))){
      heading(numbering:none,[Abstract]);if has(s("abstract")){s("abstract");parbreak()}
      for (k,l) in pairs{if m("article_type",d:"original")=="brief"{if has(s(k)){s(k);parbreak()}}else{field(l,s(k))}}
      field([Trial registration],m("trial_registration"))
    }else if has(m("trial_registration")){field([Trial registration],m("trial_registration"))}
    if meta.keywords_list.len()>0{field([Keywords],meta.keywords_list.join("; "))}
    part("abbreviations",[Abbreviations])
  }
  let method-statements()={
    if has(safe("ethics")){field([Ethical approval],safe("ethics"))}
    if has(safe("consent")){field([Informed consent],safe("consent"))}

  }
  let declarations()={
    if named{part("acknowledgements",[Acknowledgments])}
    heading(numbering:none,[Conflict of interest statement])
    if has(safe("conflict-of-interest")){safe("conflict-of-interest");parbreak()}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true);heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let capture(doc,only:false,markers:true)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<afm-art>])
      if not only and markers{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==table{[follows in the tables section.]}else{[follows in the figures section.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<afm-art> #if not only and markers{[Unnumbered table follows in the tables section.]}])
    if only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<afm-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<afm-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("afm-note").update(0)
      {
        show footnote:f=>{counter("afm-note").step();context{let n=numbering("a",counter("afm-note").get().first());[#super(n)#metadata((loc:f.location(),table:i,mark:n,body:f.body))<afm-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<afm-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(item.value.mark) #item.value.body])}
    }else{
      if not art-only and graphics and label!=none{block(width:100%,sticky:true,label)}
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{if not graphics and label!=none{block(width:100%,label)}}
    }
    if not art-only{
      if p.translated!=none{block(p.translated)}
      if kind!=table and p.note!=none{block(p.note)}
      p.footnotes
    }
  }
  let sections(only:false)={
    let doc=s("body")
    let body=if has(doc){doc.at("children",default:(doc,))}else{()}
    let methods=body.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","methodology","material and methods","patients and methods","equipment and methods"))
    if methods!=none and not only{
      let cut=range(methods+1,body.len()).find(i=>body.at(i).func()==heading and body.at(i).depth==1)
      let cut=if cut==none{body.len()}else{cut}
      capture(body.slice(0,cut).join());method-statements();capture(body.slice(cut).join())
    }else{capture(body.join(),only:only);if not only{method-statements()}}
  }
  let collect()={sections(only:true);capture({s("tables");s("figures")},only:true)}
  let supplied=has(s("supplementary"))
  let supplement()={
    set heading(numbering:none)
    heading(numbering:none,[Supplementary material])
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    show figure.where(kind:image):set figure(supplement:[Figure],numbering:"S1")
    show figure.where(kind:table):set figure(supplement:[Table],numbering:"S1")
    if has(s("supplementary")){heading(level:2,numbering:none,[Supplementary material]);s("supplementary");parbreak()}
    
  }
  let appendix()=if has(s("appendix")){
    pagebreak(weak:true)
    let material=s("appendix")
    let parts=material.at("children",default:(material,))
    let cuts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).depth==1)
    let count=calc.max(1,cuts.len())
    for i in range(count){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:parts.len())}else{parts.len()}
      counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        set heading(supplement:[Appendix],numbering:(..nums)=>if nums.pos().len()==1{letter}else{letter+"."+nums.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):e=>block(sticky:true,strong([Appendix #letter#if lower(number-text(e.body))!="appendix"{[. #e.body]}]))
        if cuts.len()==0{heading(level:1,[Appendix])}
        parts.slice(start,end).join()
      }
    }
    parbreak()
  }
  if mode in ("tables","figures"){
    heading(numbering:none,if mode=="tables"{[Tables]}else{[Figures]});collect()
    if mode=="tables"{replay(table)}else{replay(image,graphics:true)}
  }else if mode=="cover"{title();if named{part("cover-letter",[Cover letter]);part("review-response",[Response to reviewers])}}
  else if mode=="background"{title();part("supplementary",[Background file])}
  else if mode=="checklist"{title();part("guideline-checklist",[Guideline checklist])}
  else if mode=="related"{title();if named{part("related-paper",[Related paper])}}
  else if mode=="title"{details()}
  else{
    details();pagebreak(weak:true);abstract();sections();capture({s("tables");s("figures")},markers:false)
    declarations();refs()
    context if query(<afm-art>).any(x=>x.value.kind==table){pagebreak(weak:true);heading(numbering:none,[Tables]);replay(table)}
    context if query(<afm-art>).any(x=>x.value.kind==image){pagebreak(weak:true);heading(numbering:none,[Figures]);replay(image,graphics:true)}
    part("figure-legends",[Figure legends]);appendix()
    if mode=="complete"{if supplied{pagebreak(weak:true);part("supplementary",[Background file])};part("guideline-checklist",[Guideline checklist]);if named{part("related-paper",[Related paper]);part("cover-letter",[Cover letter]);part("review-response",[Response to reviewers])}}
    else {if supplied{[Background material is supplied separately.];parbreak()};if has(s("guideline-checklist")){[Guideline checklist is supplied separately.];parbreak()};if named and has(s("related-paper")){[Related papers are supplied separately.];parbreak()};if named and (has(s("cover-letter")) or has(s("review-response"))){[Cover letter and response are supplied separately.];parbreak()}}
  }
}

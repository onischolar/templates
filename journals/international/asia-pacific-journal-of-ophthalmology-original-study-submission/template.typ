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
  let mode=m("document_mode",d:"complete")
  let lead=15.6pt
  let safe(k)=s(if named{k}else{k+"-blind"})
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  let section-number(..nums)=if nums.pos().len()==1{numbering("1.",..nums.pos())}else{numbering("1.1",..nums.pos())}
  set heading(numbering:section-number)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  set table(inset:(x:5pt,y:7.8pt),align:left+top)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  set figure.caption(separator:[. ])
  show footnote.entry:e=>context if not query(<apjo-table-note>).any(x=>x.value.loc==e.note.location()) and not query(<apjo-source-note>).any(x=>x.value==e.note.location()){e}
  set footnote.entry(separator:none)
  let field(label,v)=if has(v){[*#label:* #v];parbreak()}
  let part(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let title()=block(width:100%,below:lead,sticky:true,strong(meta.title))
  let signatures()=if named{
    if authors.len()>0{authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}]).join([, ]);parbreak()}
    for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
    for a in authors {
      if has(a.at("present_address",default:"")){field([Present address (#a.name)],a.present_address)}
      if has(a.at("email",default:"")){field([Email (#a.name)],a.email)}
    }
    for a in authors.filter(a=>a.at("corresponding",default:false)){field([Corresponding author],a.name)}
    field([Correspondence address],m("correspondence_address"))
    field([Joint first authors],m("joint_first_authors"))
  }
  let details()={
    title();signatures();field([Text word count],m("word_count"))
    field([Competing interests],safe("conflict-of-interest"))
    field([Role of funding source],safe("funding"))
    field([Permission for figures],safe("figure-permission"))
  }
  let abstract()={
    let pairs=(("abstract-purpose",[Purpose]),("abstract-design",[Design]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
    if has(s("abstract")) or pairs.any(p=>has(s(p.first()))){
      heading(numbering:none,[Abstract])
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,l) in pairs{field(l,s(k))}
    }
    if meta.keywords_list.len()>0{field([Keywords],meta.keywords_list.join("; "))}
    if mode!="complete"{field([Abbreviations],s("abbreviations"))}
  }
  let method-statements()={
    if has(safe("ethics")){field([Ethical approval],safe("ethics"))}
    if has(safe("consent")){field([Informed consent],safe("consent"))}
  }
  let declarations()={
    if has(s("acknowledgements")) or has(safe("funding")) or has(safe("conflict-of-interest")){
      heading(numbering:none,[Acknowledgments])
      if named and has(s("acknowledgements")){s("acknowledgements");parbreak()}
      field([Funding],safe("funding"));field([Financial disclosures],safe("conflict-of-interest"))
    }
    if named{part("author-contributions",[Author contributions])}
    if has(safe("data-availability")){heading(numbering:none,[Data availability statement]);safe("data-availability");parbreak()}
    if has(safe("ai-disclosure")){heading(numbering:none,[Declaration of generative AI and AI-assisted technologies in the manuscript preparation process]);safe("ai-disclosure");parbreak()}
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
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<apjo-art>])
      if not only and markers{block(width:100%,[#f.supplement #if n!=none{n} #[supplied separately.]])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<apjo-art> #if not only and markers{[Unnumbered table is supplied separately.]}])
    if only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<apjo-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<apjo-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("apjo-note").update(0)
      {
        show footnote:f=>{counter("apjo-note").step();context{let n=numbering("a",counter("apjo-note").get().first());[#super(n)#metadata((loc:f.location(),table:i,mark:n,body:f.body))<apjo-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<apjo-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(item.value.mark) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{if label!=none{block(width:100%,label)}}
    }
    if not art-only{
      if p.translated!=none{block(p.translated)}
      if kind!=table and p.note!=none{block(p.note)}
      p.footnotes
    }
  }
  let official=(("introduction",[Introduction]),("methods",[Materials and Methods]),("results",[Results]),("discussion",[Discussion]),("conclusions",[Conclusions]))
  let classify(e)=if e.func()==heading and e.depth==1{
    let k=lower(number-text(e.body))
    if k in ("materials and methods","material and methods","methods","methodology"){"methods"}
    else if k=="conclusion"{"conclusions"}
    else if official.any(p=>p.first()==k){k}
  }
  let sections(only:false)={
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let groups=(:)
    let cur="preamble"
    for e in nodes{
      let k=classify(e)
      if k!=none{cur=k}
      groups.insert(cur,groups.at(cur,default:())+(e,))
    }
    if groups.at("preamble",default:()).len()>0{capture(groups.at("preamble").join(),only:only)}
    for (k,label) in official{
      let body=groups.at(k,default:())
      let extra=s(k)
      if body.len()>0 or has(extra) or (k=="methods" and (has(safe("ethics")) or has(safe("consent")))){
        if body.len()>0 and classify(body.first())==k{if only{capture(body.join(),only:true)}else{body.first();capture(body.slice(1).join())}}
        else{if not only{heading(numbering:section-number,label)};capture(body.join(),only:only)}
        if has(extra){capture(extra,only:only)}
        if k=="methods" and not only{method-statements()}
      }
    }
  }
  let collect()={sections(only:true);capture({s("tables");s("figures")},only:true)}
  let supplied=("appendix","supplementary").any(k=>has(s(k)))
  let supplement()={
    set heading(numbering:none)
    heading(numbering:none,[Supplementary Digital Content])
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    show figure.where(kind:image):set figure(supplement:[Figure],numbering:"S1")
    show figure.where(kind:table):set figure(supplement:[Table],numbering:"S1")
    if has(s("appendix")){heading(level:2,numbering:none,[Appendix A]);s("appendix");parbreak()}
    if has(s("supplementary")){heading(level:2,numbering:none,[Supplementary material]);s("supplementary");parbreak()}
    if mode=="supplement"{refs()}
  }
  if mode in ("tables","figures"){
    heading(numbering:none,if mode=="tables"{[Tables]}else{[Figures]})
    collect()
    if mode=="tables"{replay(table)}else{replay(image,graphics:true,art-only:true)}
  }else if mode=="cover"{title();if named{part("cover-letter",[Cover note]);part("previous-review-response",[Previous reviews and responses])}}
  else if mode=="title"{details();field([Abbreviations],s("abbreviations"))}
  else if mode=="supplement"{title();supplement()}
  else{
    if mode=="complete" {details();field([Abbreviations],s("abbreviations"));pagebreak(weak:true);title()}
    else {title();if named{signatures()}}
    abstract();sections();declarations()
    capture({s("tables");s("figures")},markers:false)
    refs()
    context if mode=="complete" and query(<apjo-art>).any(x=>x.value.kind==table){pagebreak(weak:true);heading(numbering:none,[Tables]);replay(table)}
    context if query(<apjo-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none,[Figure Legends]);replay(image);s("figure-legends");parbreak()}
    if mode=="complete"{
      context if query(<apjo-art>).any(x=>x.value.kind==image){pagebreak(weak:true);heading(numbering:none,[Figures]);replay(image,graphics:true,art-only:true)}
      if supplied{pagebreak(weak:true);supplement()}
      if named{part("cover-letter",[Cover note]);part("previous-review-response",[Previous reviews and responses])}
    }else{
      if supplied{[Supplementary Digital Content is supplied separately.];parbreak()}
      if named and (has(s("cover-letter")) or has(s("previous-review-response"))){[Cover note and previous review materials are supplied separately.];parbreak()}
    }
  }
}

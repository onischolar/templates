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
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(body:[Conclusion]).or(heading.where(body:[Conclusions])).or(heading.where(body:[CONCLUSION])).or(heading.where(body:[CONCLUSIONS])):set text(style:"italic",weight:"regular")
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  set table(stroke:(_,y)=>if y==0{(top:0.5pt)},inset:(x:5pt,y:7.8pt),align:left+top)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  set figure.caption(separator:[. ])
  show footnote.entry:e=>context if not query(<apr-table-note>).any(x=>x.value.loc==e.note.location()) and not query(<apr-source-note>).any(x=>x.value==e.note.location()){e}
  set footnote.entry(separator:none)
  let field(label,v)=if has(v){[*#label:* #v];parbreak()}
  let title()=block(width:100%,below:lead,sticky:true,strong(meta.title))
  let signatures()=if named{
    if authors.len()>0{authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}]).join([, ]);parbreak()}
    for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
    for a in authors {
      if has(a.at("present_address",default:"")){field([Present address (#a.name)],a.present_address)}
      if has(a.at("email",default:"")){field([Email (#a.name)],a.email)}
      if a.at("corresponding",default:false){field([ORCID (#a.name)],a.at("orcid",default:""))}
    }
    field([Correspondence address],m("correspondence_address"))
  }
  let cover()=if named and has(s("cover-letter")){
    heading(numbering:none,[Cover Letter]);s("cover-letter");parbreak()
  }
  let abstract()=if has(s("abstract")) or meta.keywords_list.len()>0{
    pagebreak(weak:true)
    heading(numbering:none,[Abstract]);s("abstract");parbreak()
    if meta.keywords_list.len()>0{field([Keywords],meta.keywords_list.join("; "))}
  }
  let declarations()={
    pagebreak(weak:true);heading(numbering:none,[Conflict of Interest])
    if has(safe("conflict-of-interest")){safe("conflict-of-interest");parbreak()}
    pagebreak(weak:true);heading(numbering:none,[Acknowledgments])
    if named and has(s("acknowledgements")){s("acknowledgements");parbreak()}
    field([Funding],safe("funding"))
    if named and has(s("author-contributions")){field([Author contributions],s("author-contributions"))}
    pagebreak(weak:true);heading(numbering:none,[Data Availability])
    if has(safe("data-availability")){safe("data-availability");parbreak()}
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
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<apr-art>])
      if not only and markers{block(width:100%,[Insert #f.supplement #if n!=none{n} here.])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<apr-art> #if not only and markers{[Unnumbered table follows the references.]}])
    if only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<apr-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<apr-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("apr-note").update(0)
      {
        show footnote:f=>{counter("apr-note").step();context{let n=numbering("a",counter("apr-note").get().first());[#super(n)#metadata((loc:f.location(),table:i,mark:n,body:f.body))<apr-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<apr-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(item.value.mark) #item.value.body])}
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
  let official=(("introduction",[Introduction]),("methods",[Materials and Methods]),("results",[Results]),("discussion",[Discussion]))
  let classify(e)=if e.func()==heading and e.depth==1{
    let k=lower(number-text(e.body))
    if k in ("materials and methods","material and methods","methods","methodology"){"methods"}
    else if k in ("conclusion","conclusions"){"discussion"}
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
      if body.len()>0 or has(extra) or (k=="discussion" and has(s("conclusions"))) or (k=="methods" and has(safe("ethics"))){
        if not only{pagebreak(weak:true)}
        if body.len()>0 and classify(body.first())==k and (k!="discussion" or lower(number-text(body.first().body))=="discussion"){if only{capture(body.join(),only:true)}else{body.first();capture(body.slice(1).join())}}
        else{if not only{heading(numbering:none,label)};capture(body.join(),only:only)}
        if has(extra){capture(extra,only:only)}
        if k=="discussion" and has(s("conclusions")){capture(s("conclusions"),only:only)}
        if k=="methods" and not only{field([Ethics approval],safe("ethics"))}
      }
    }
  }
  let collect()={sections(only:true);capture({s("tables");s("figures")},only:true)}
  let supplement()={
    heading(numbering:none,[Supplementary information])
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    set heading(numbering:"A.1")
    s("appendix");s("supplementary")
    if mode=="supplement"{refs()}
  }
  if mode in ("tables","figures","legends"){
    heading(numbering:none,if mode=="tables"{[Tables]}else if mode=="figures"{[Figures]}else{[Figure Legends]})
    collect()
    if mode=="tables"{replay(table)}else{replay(image,graphics:mode=="figures",art-only:mode=="figures");if mode=="legends"{s("figure-legends")}}
  }else if mode=="cover"{cover()}
  else if mode=="supplement"{title();supplement()}
  else{
    if mode=="complete" and named and has(s("cover-letter")){cover();pagebreak(weak:true)}
    title();signatures();field([Running title],m("short_title"))
    abstract()
    sections()
    declarations()
    capture({s("tables");s("figures")},markers:false)
    refs()
    context if query(<apr-art>).any(x=>x.value.kind==table){pagebreak(weak:true);heading(numbering:none,[Tables]);replay(table)}
    context if query(<apr-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none,[Figure Legends]);replay(image);s("figure-legends")}
    context if query(<apr-art>).any(x=>x.value.kind==image){pagebreak(weak:true);heading(numbering:none,[Figures]);replay(image,graphics:true,art-only:true)}
    if has(s("appendix")) or has(s("supplementary")){pagebreak(weak:true);supplement()}
    if mode=="main" and named and has(s("cover-letter")){[Cover letter supplied separately.];parbreak()}
  }
}

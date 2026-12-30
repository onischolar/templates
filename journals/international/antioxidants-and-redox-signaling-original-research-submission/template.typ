#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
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
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+center,header:if named and mode in ("main","complete"){align(right,text(size:10pt,if has(m("first_author_surname")){m("first_author_surname")}else if authors.len()>0{authors.first().name}))})
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show raw:set text(font:mono-stack,size:0.9em)
  show raw.where(block:true):set par(justify:false,leading:0.45em)
  show raw.where(block:true):oni-raw-block
  set table(stroke:none,inset:(x:6pt,y:1pt),align:left+top)
  show table.cell:set par(leading:1.8pt,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  set figure.caption(separator:[. ])
  show footnote.entry:e=>context if not query(<ars-table-note>).any(x=>x.value.loc==e.note.location()) and not query(<ars-source-note>).any(x=>x.value==e.note.location()){e}
  set footnote.entry(separator:none)
  let field(label,v)=if has(v){[*#label:* #v];parbreak()}
  let part(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let title()=block(width:100%,below:lead,sticky:true,strong(meta.title))
  let signatures()=if named{
    if authors.len()>0{authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}]).join([, ]);parbreak()}
    for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
  }
  let correspondence()=if named{
    for a in authors.filter(a=>a.at("corresponding",default:false)){
      let affiliation=units(a).join("; ")
      field([Correspondence],a.name)
      field([Affiliation],affiliation)
      field([Email],a.at("email",default:""))
    }
    field([Correspondence address],m("correspondence_address"))
  }
  let abstract()={
    let pairs=(("abstract-aims",[Aims]),("abstract-results",[Results]),("abstract-innovation",[Innovation]),("abstract-conclusions",[Conclusion]))
    if has(s("abstract")) or pairs.any(p=>has(s(p.first()))) or has(safe("trial-registration")){
      heading(numbering:none,[Abstract])
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,l) in pairs{field(l,s(k))}
      field([Trial registration],safe("trial-registration"))
    }
    if meta.keywords_list.len()>0{field([Keywords],meta.keywords_list.join("; "))}
  }
  let declarations()={
    if named{part("acknowledgements",[Acknowledgments])}
    heading(numbering:none,[Author Contributions])
    if named and has(s("author-contributions")){s("author-contributions");parbreak()}
    if has(safe("ai-declaration")){heading(numbering:none,[AI disclosure]);safe("ai-declaration");parbreak()}
    heading(numbering:none,[Statements and Declarations])
    for (k,l) in (("ethics",[Ethical considerations]),("consent-to-participate",[Consent to participate]),("consent-for-publication",[Consent for publication]),("conflict-of-interest",[Declaration of conflicting interest]),("funding",[Funding statement]),("data-availability",[Data availability])){
      heading(level:2,numbering:none,l)
      if has(safe(k)){safe(k)}else if named{[Not applicable]}else{[Withheld for anonymous review.]}
      parbreak()
    }
    if named{
      for a in authors{if has(a.at("present_address",default:"")){field([Present address (#a.name)],a.present_address)}}
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let capture(doc,only:false,markers:true,innovation:false)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes,innovation:innovation))<ars-art>])
      if not only and markers{block(width:100%,[#f.supplement #if n!=none{n} supplied separately.])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none,innovation:false))<ars-art> #if not only and markers{[Unnumbered table supplied separately.]}])
    if only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<ars-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false)=context for (i,p) in query(<ars-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("ars-note").update(0)
      {
        show footnote:f=>{
          counter("ars-note").step()
          context{
            let n=counter("ars-note").get().first()
            let total=query(<ars-table-note>).filter(x=>x.value.table==i).len()
            let mark=if total>4{numbering("a",n)}else{("*","†","‡","§").at(calc.min(n,4)-1)}
            [#super(mark)#metadata((loc:f.location(),table:i,mark:mark,body:f.body))<ars-table-note>]
          }
        }
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<ars-table-note>).filter(x=>x.value.table==i){set par(leading:1.8pt,spacing:3pt);[#super(item.value.mark) #item.value.body];parbreak()}
    }else{
      if graphics{align(center,p.body)}
      if label!=none{block(width:100%,label)}
    }
    if p.translated!=none{block(p.translated)}
    if kind!=table and p.note!=none{block(p.note)}
    p.footnotes
  }
  let official=(
    ("introduction",[Introduction]),("results",[Results]),("discussion",[Discussion]),("innovation",[Innovation]),("methods",[Materials and Methods]),
  )
  let classify(e)=if e.func()==heading and e.depth==1{
    let k=lower(number-text(e.body))
    if k in ("materials and methods","material and methods","methods","methodology"){"methods"}else if official.any(p=>p.first()==k){k}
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
      let content=s(k)
      if body.len()>0 or has(content) or (k=="innovation" and has(s("innovation-figure"))){
        if not only{pagebreak(weak:true)}
        if body.len()>0 and classify(body.first())==k{if only{capture(body.join(),only:true)}else{body.first();capture(body.slice(1).join())}}
        else{if not only{heading(numbering:none,label)};capture(body.join(),only:only)}
        if has(content){capture(content,only:only)}
        if not only and k=="innovation" and has(s("innovation-figure")){
          context for p in query(<ars-art>).map(x=>x.value).filter(x=>x.innovation and x.kind==image){block(width:100%,[#p.supplement #p.n summary illustration supplied separately.])}
        }
      }
    }
  }
  let collect()={
    capture(s("innovation-figure"),only:true,innovation:true)
    sections(only:true)
    capture({s("tables");s("figures")},only:true)
  }
  let supplementary()={
    heading(numbering:none,[Supplementary information])
    set heading(numbering:"A.1")
    set figure(numbering:"S1")
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    s("appendix");s("supplementary")
    if mode=="supplement"{refs()}
  }
  if mode in ("figures","legends","tables"){
    heading(numbering:none,if mode=="tables"{[Tables]}else if mode=="figures"{[Figures]}else{[Figure Legends]})
    collect()
    if mode=="tables"{set par(leading:1.8pt,spacing:3pt);replay(table)}
    else{
      replay(image,graphics:mode=="figures")
      if mode=="legends"{s("figure-legends")}
    }
  }else if mode=="cover"{title();if named{s("cover-letter")}}
  else if mode=="supplement"{title();supplementary()}
  else{
    title();signatures()
    field([Word count],m("word_count"))
    abstract()
    capture(s("innovation-figure"),only:true,innovation:true)
    sections()
    part("abbreviations",[Abbreviations Used])
    declarations()
    capture({s("tables");s("figures")},markers:false)
    refs()
    correspondence()
    if mode=="complete"{
      context if query(<ars-art>).any(x=>x.value.kind==table){pagebreak(weak:true);heading(numbering:none,[Tables]);set par(leading:1.8pt,spacing:3pt);replay(table)}
      context if query(<ars-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none,[Figures]);replay(image,graphics:true);s("figure-legends")}
      if has(s("appendix")) or has(s("supplementary")){pagebreak(weak:true);supplementary()}
      if named{part("cover-letter",[Cover Letter])}
    }else{
      context if query(<ars-art>).any(x=>x.value.kind==image){[Figures and figure legends are supplied separately.];parbreak()}
      context if query(<ars-art>).any(x=>x.value.kind==table){[Tables are supplied separately.];parbreak()}
      if has(s("appendix")) or has(s("supplementary")){[Supporting information is supplied separately.];parbreak()}
      if named and has(s("cover-letter")){[Cover letter is supplied separately.];parbreak()}
    }
  }
}

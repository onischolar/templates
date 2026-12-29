#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, default: none) = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let has(k) = slot(k) not in (none, [], [ ])


  let mode=get("document_mode",default:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let unit(u)=if u.at("name_en",default:"")!=""{u.name_en}else{u.at("name",default:"")}
  let units(a)=a.at("affiliation_list",default:()).map(unit).filter(x=>x!="").dedup()
  let all-units=authors.map(units).flatten().dedup()
  let part(k,h,allow:true)=if allow and has(k){heading(numbering:none,outlined:false,h);slot(k);parbreak()}
  let field(k,h)=if get(k,default:"")!=""{[#strong(h) #get(k)];parbreak()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1")
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:(..ns)=>if ns.pos().len()==1{numbering("1.",ns.pos().first())}else if ns.pos().len()==2{numbering("1.1.",..ns.pos())}else{numbering("1.1",..ns.pos())})
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set heading(numbering:none)
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading:set block(above:20pt,below:10pt,sticky:true)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(justify:false)
  set table(align:(x,y)=>if x==0{left+top}else{right+top},inset:4pt,stroke:(x,y)=>if y==0{(top:0.8pt,bottom:0.5pt)}else{none})
  show table.cell:set par(leading:15.6pt,spacing:5pt)
  set footnote(numbering:page-footnotes(n=>"*"*n))
  set footnote.entry(gap:15.6pt)
  show footnote.entry:set text(size:12pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  let title()={
    set par.line(numbering:none)
    if meta.title!=""{block(width:100%,below:12pt,text(size:16pt,weight:"bold",meta.title))}
    if named and authors.len()>0{
      let contacts=authors.filter(a=>a.at("corresponding",default:false))
      if contacts.len()==0{contacts=authors.filter(a=>a.at("email",default:"")!="").slice(0,calc.min(1,authors.filter(a=>a.at("email",default:"")!="").len()))}
      block(width:100%,authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(all-units.position(x=>x==u)+1)).join(","))}#if contacts.len()>0 and a==contacts.first(){footnote(numbering:n=>"*",{
        for b in contacts{[Corresponding author: #b.name #if b.at("email",default:"")!=""{link("mailto:"+b.email,b.email)}];parbreak()}
        field("correspondence_address",[Postal address:]);field("telephone",[Telephone:]);field("fax",[Fax:])
      })}]).join(", "))
      for (i,u) in all-units.enumerate(){[#super(str(i+1)) #u];parbreak()}
      for a in authors{
        if a.at("email",default:"")!="" and a not in contacts{block(width:100%,[#a.name: #a.email])}
      }
    }
  }
  let appendix()=if has("appendix"){
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first()).]}else{numbering("A.1",..ns.pos())},supplement:[Appendix])
    let ap=slot("appendix");let nodes=ap.at("children",default:(ap,))
    if not nodes.any(x=>x.func()==heading and x.at("depth",default:1)==1){heading(numbering:none)[Appendix A]}
    ap
  }
  let manuscript()={
    set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-clearance:7pt) if get("line_numbers",default:true) and mode in ("manuscript","review-copy")
    show selector(table).or(figure,footnote.entry):set par.line(numbering:none)
    if meta.title!=""{block(width:100%,text(size:16pt,weight:"bold",meta.title))}
    part("abstract","Abstract")
    if meta.keywords_list.len()>0{[*Keywords:* #meta.keywords_list.sorted(key:x=>lower(x)).join("; ")];parbreak()}
    part("nomenclature","Nomenclature")
    slot("body")
    part("acknowledgements","Acknowledgement",allow:named)
    if has("bibliography") or has("bib_manual"){
      heading(numbering:none)[References]
      if has("bibliography"){render-bib(slot("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)}else{slot("bib_manual")}
    }
    appendix();slot("tables");slot("figures");part("supporting-information","Supporting information")
  }
  let support()={
    set heading(numbering:"S1.1")
    set figure(numbering:"S1")
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    part("appendix","Appendix");part("supporting-information","Supplementary material")
  }
  let capture-art(content,source-only:false,inline:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context{
      let p=oni-parts(f)
      if p==none{if not source-only{f};return}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      if inline{f;return}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<bib-art>])
      if not source-only{
        block(width:100%,text(style:"italic",[#if f.kind==table{[Insert Table]}else{[Insert Figure]} #n here.]))
      }
    }
    show table:t=>if inline{t}else{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<bib-art>#if not source-only{[Unnumbered table appears at the end of the manuscript.] }])}
    show image:i=>if inline{i}else{pdf.artifact([#metadata((kind:image,n:none,supplement:[Figure],body:i,title:none,note:none,translated:none,footnotes:[]))<bib-art>#if not source-only{[Figure artwork appears at the end of the manuscript.] }])}
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<bib-hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let deferred(k,legends:false,images-only:false)=context{
    let items=query(<bib-art>).map(m=>m.value).filter(x=>x.kind==k)
    if legends and items.len()>0{pagebreak(weak:true);heading(numbering:none)[Figure legends]}
    for (i,x) in items.enumerate(){
      let cap=if x.n!=none or x.title!=none{[#strong[#if k==image{[Fig.]}else{x.supplement} #x.n.] #if x.title!=none{x.title}]}
      if not legends and (i>0 or mode in ("manuscript","review-copy")){pagebreak(weak:true)}
      if k==table{
        if cap!=none{block(width:100%,sticky:true,below:5pt,cap)}
        x.body
      }else{
        if not legends{align(center,x.body)}
        if not images-only{if cap!=none{block(width:100%,cap)}}
      }
      if not images-only{
        if x.translated!=none{x.translated}
        if x.note!=none{x.note}
        x.footnotes
      }
    }
  }

  set footnote.entry(separator:none) if mode in ("figures-file","tables-file")
  show footnote.entry:e=>context{if not query(<bib-hidden-note>).any(m=>m.value==e.note.location()){e}}
  if mode in ("figures-file","tables-file"){
    capture-art({for k in ("abstract","nomenclature","body"){slot(k)};appendix();slot("tables");slot("figures");slot("supporting-information")},source-only:true)
    deferred(if mode=="tables-file"{table}else{image})
  }else if mode=="title-page"{title()}
  else if mode=="reviewers"{if named{part("suggested-reviewers","Suggested reviewers")}}
  else if mode=="supplement"{title();support();if has("bibliography"){heading(numbering:none)[References];render-bib(slot("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)}}
  else{
    title()
    if meta.title!="" and (has("abstract") or has("body")){pagebreak(weak:true)}
    capture-art(manuscript())
    deferred(table);deferred(image)
    if mode=="review-copy" and named and has("suggested-reviewers"){pagebreak(weak:true);part("suggested-reviewers","Suggested reviewers")}
  }
}

#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(table-align:left)
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("document_mode",default:"main")
  let lead=10pt
  let kind=m("article_type",default:"article")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:center+bottom)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  set table(inset:(x:5pt,y:7.8pt),align:left+top)
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set figure.caption(separator:[. ])
  
  show footnote.entry:e=>context if not query(<crt-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<crt-endnote>).any(m=>m.value.loc==e.note.location()) and (mode not in ("figures","tables","toc") or not query(<crt-source-note>).any(m=>m.value==e.note.location())){e}
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:lead,spacing:lead)
  set footnote.entry(separator:none)
  let field(label,v)=if has(v){[#strong(label) #v];parbreak()}
  let part(k,label)=if has(s(k)){
    let v=s(k)
    if not v.at("children",default:(v,)).any(e=>e.func()==heading and e.body==label){heading(numbering:none,label)}
    v;parbreak()
  }
  let safe(k)=s(if named{k}else{k+"-blind"})
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:14pt,weight:"bold",meta.title))}
  let details()={
    field([Article type:],(article:[Article],communication:[Communication],review:[Review],perspective:[Perspective]).at(kind))
    title()
    if named{
      authors.map(a=>[
        #a.name
        #if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}
        #if a.at("corresponding",default:false){super("*")}
        #if a.at("equal_contribution",default:false){super("‡")}
      ]).join([, ])
      parbreak()
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
      for a in c.slice(0,calc.min(1,c.len())){field([Corresponding author:],a.name);field([Email:],a.at("email",default:""))}
      field([Correspondence address:],m("correspondence_address"))

      for a in authors{
        field([ORCID (#a.name):],a.at("orcid",default:""))
        field([Present address (#a.name):],a.at("present_address",default:""))
      }
      if authors.any(a=>a.at("equal_contribution",default:false)){[‡ These authors contributed equally to this work.];parbreak()}
    }
    if not named{}
  }
  let abstract()={
    if has(s("abstract")){heading(numbering:none,[Abstract]);s("abstract");parbreak()}
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
  }
  let toc()=if has(s("toc-graphic")){
    block(width:100%,above:6pt,below:8pt,align(center,{
      show figure:f=>f.body
      set image(width:3.33in,height:1.88in,fit:"contain")
      s("toc-graphic")
    }))
  }
  let clean-body()={
    let doc=s("body")
    if kind in ("review","perspective"){
      if has(doc){doc}
      for (k,label) in (("introduction",[Introduction]),("methods",[Experimental Procedures]),("results",[Results]),("discussion",[Discussion])){if has(s(k)){heading(label);s(k);parbreak()}}
      if has(safe("ethics")) or has(safe("consent")){heading(numbering:none,[Ethical approval and consent]);safe("ethics");field([Informed consent:],safe("consent"))}
    }else{
      let defs=(("introduction",[Introduction],([Introduction],[INTRODUCTION])),("methods",[Experimental Procedures],([Experimental Procedures],[Methods],[Materials and Methods],[Materials and methods])),("results",[Results],([Results],[RESULTS])),("discussion",[Discussion],([Discussion],[DISCUSSION])))
      let parts=if has(doc){doc.at("children",default:(doc,))}else{()}
      let indices=defs.map(d=>parts.position(e=>e.func()==heading and e.depth==1 and e.body in d.at(2)))
      let emitted=()
      let has-part(q)=has(s(defs.at(q).first())) or (q==1 and (has(safe("ethics")) or has(safe("consent"))))
      let content-of(q)={s(defs.at(q).first());parbreak();if q==1 and (has(safe("ethics")) or has(safe("consent"))){heading(level:2,numbering:none,[Ethical approval and consent]);safe("ethics");field([Informed consent:],safe("consent"))}}
      for (i,e) in parts.enumerate(){
        if i in indices{
          let q=indices.position(v=>v==i)
          for k in range(q){if indices.at(k)==none and k not in emitted and has-part(k){heading(defs.at(k).at(1));content-of(k);emitted.push(k)}}
          e;content-of(q);emitted.push(q)
        }else{e}
      }
      for k in range(defs.len()){if k not in emitted and has-part(k){heading(defs.at(k).at(1));content-of(k)}}
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let capture(doc,only:false,markers:true)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<crt-art>])
      if not only and markers{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==image{[appears after the figure legends.]}else{[appears after References.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<crt-art> #if not only and markers{[Unnumbered table appears after References.]}])
    if only{
      set heading(outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<crt-source-note>])}
      doc
    }else{
      show footnote:f=>context{pdf.artifact([#metadata((loc:f.location(),))<crt-endnote>]); [ (#f.body)]}
      doc
    }
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<crt-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("crt-note").update(0)
      {
        show footnote:f=>{counter("crt-note").step();context{let n=numbering("a",counter("crt-note").get().first());[#super(emph(n))#metadata((loc:f.location(),table:i,mark:n,body:f.body))<crt-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<crt-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(emph(item.value.mark)) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{
        if label!=none{block(width:100%,label)}
      }
    }
    if not art-only{if p.translated!=none{block(p.translated)};if kind!=table and p.note!=none{block(p.note)};p.footnotes}
  }
  let appendices()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    s("appendix")
  }
  let supp()={
    title()
    part("supplementary",[Supplementary material])
    if mode=="supplement"{refs()}
  }
  if mode=="supplement"{supp()}
  else if mode=="toc"{set page(width:3.33in,height:1.88in,margin:0pt,numbering:none);show figure:f=>f.body;set image(width:3.33in,height:1.88in,fit:"contain");s("toc-graphic")}
  else if mode=="cover"{title();if named{part("cover-letter",[Cover letter])}}
  else{
    details()
    if has(s("toc-graphic")){pagebreak(weak:true);toc();counter(figure.where(kind:image)).update(0)}
    if ("abstract","body","introduction","methods","results","discussion").any(k=>has(s(k))){pagebreak(weak:true)}
    abstract()
    capture(clean-body())
    if has(s("supporting-note")){part("supporting-note",[Supporting Information])}
    if has(safe("funding")){part(if named{"funding"}else{"funding-blind"},[Funding])}
    if named and has(s("acknowledgements")){part("acknowledgements",[Acknowledgment])}
    if named and has(s("author-contributions")){part("author-contributions",[Author Contributions])}
    if has(safe("competing-interests")){heading[Conflict of Interest];safe("competing-interests")}
    if has(safe("data-availability")){heading[Data Availability];safe("data-availability")}
    if has(safe("ai-declaration")){heading[AI Disclosure];safe("ai-declaration")}
    capture({s("tables");s("figures")},markers:false)
    if has(s("appendix")){pagebreak(weak:true);capture(appendices())}
    refs()
    if kind in ("review","perspective") and named{part("author-biographies",[Author Biographies])}
    context if query(<crt-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
    context if query(<crt-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true);heading(numbering:none,[Figure Legends]);replay(image,graphics:false);s("figure-legends")
    }
    context if query(<crt-art>).any(m=>m.value.kind==image){pagebreak(weak:true);replay(image,graphics:true,art-only:true)}
    if mode=="complete"{
      if has(s("supplementary")){pagebreak(weak:true);supp()}
      if named and has(s("cover-letter")){pagebreak(weak:true);part("cover-letter",[Cover letter])}
      if kind not in ("review","perspective") and named{part("author-biographies",[Author Biographies])}
    }else{
      if has(s("supplementary")){[Supporting information is submitted as a separate file.];parbreak()}
      if named and has(s("cover-letter")){[The cover letter is supplied separately.];parbreak()}
      if kind not in ("review","perspective") and named and has(s("author-biographies")){[Author biographies are included only in Reviews and Perspectives; see the complete manuscript.];parbreak()}
    }
  }
}

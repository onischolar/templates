#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(table-align:left)
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("document_mode",default:"main")
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:if mode=="figures"{none}else{"1"},number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show table:set par.line(numbering:none)
  show heading.where(level:3):set text(style:"italic")
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set figure.caption(separator:[. ])
  set footnote.entry(separator:none)
  show footnote.entry:e=>context if not query(<jlgtd-table-note>).any(x=>x.value.loc==e.note.location()) and not query(<jlgtd-source-note>).any(x=>x.value==e.note.location()){e}
  let field(label,v)=if has(v){[#strong(label) #v];parbreak()}
  let part(k,label)=if has(s(k)){
    let v=s(k)
    if not v.at("children",default:(v,)).any(e=>e.func()==heading and e.body==label){heading(numbering:none,label)}
    v;parbreak()
  }
  let safe(k)=s(if named{k}else{k+"-blind"})
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,strong(meta.title))}
  let signatures(details:true)=if named{
    if authors.len()>0{
      authors.map(a=>[
        #a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}
        #if details and has(a.at("orcid",default:"")){[ (ORCID: #a.orcid)]}
       ]).join([, ]);parbreak()
    }
    if details{
      for (i,u) in orgs.enumerate(){[#(i+1) #u];parbreak()}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
      for a in c{field([Corresponding author:],a.name);field([Email:],a.at("email",default:""))}
      for a in authors{if has(a.at("present_address",default:"")){field([Present address (#a.name):],a.present_address)}}
      field([Address:],m("correspondence_address"));field([Telephone:],m("correspondence_phone"));field([Fax:],m("correspondence_fax"));part("author-credentials",[Authors’ degrees and positions])
    }
  }
  let details()={
    title()
    if named{
      field([Running title:],m("short_title"));signatures()
      field([Précis word count:],m("precis_word_count"));field([Abstract word count:],m("abstract_word_count"));field([Body word count:],m("word_count"))
      field([Figures:],m("figure_count"));field([Tables:],m("table_count"));field([Online-only figures:],m("online_figure_count"));field([Online-only tables:],m("online_table_count"))
      part("reprint-address",[Reprint address]);part("author-note",[Author notes])
      if has(s("funding")){part("funding",[Sources of financial support])}
      else if m("funding_status")=="none"{field([Sources of financial support:],[None.])}
      part("funding-role",[Role of the funding source]);part("irb-status",[IRB status])
      if has(s("conflict-of-interest")){part("conflict-of-interest",[Declaration of Interests])}
      else if m("conflict_status")=="none"{field([Declaration of Interests:],[None.])}
      part("author-contributions",[Author Contribution Statement])
      part("trial-registration",[Trial registration]);part("acknowledgements",[Acknowledgements])
    }
  }
  let abstract()={
    part("precis",[Précis])
    let parts=(("abstract-objectives",[Objectives]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
    if has(s("abstract")) or parts.any(p=>has(s(p.first()))){
      heading(numbering:none,[Abstract])
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,l) in parts{field([#l:],s(k))}
    }
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
  }
  let declaration(k,label)=if has(safe(k)){heading(numbering:none,label);safe(k);parbreak()}
  let declarations()={
    declaration("data-availability",[Data availability])
  }
  let core-body()={
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let methods=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","methodology","material and methods"))
    if methods!=none{
      nodes.slice(0,methods+1).join()
      if has(safe("ethics")){field([Ethical approval:],safe("ethics"))}
      if has(safe("consent")){field([Consent:],safe("consent"))}
      if has(safe("ai-disclosure")){field([AI disclosure:],safe("ai-disclosure"))}
      
      nodes.slice(methods+1).join()
    }else{
      nodes.join()
      parbreak()
      if has(safe("ethics")){field([Ethical approval:],safe("ethics"))}
      if has(safe("consent")){field([Consent:],safe("consent"))}
      if has(safe("ai-disclosure")){field([AI disclosure:],safe("ai-disclosure"))}
      
    }
    s("tables");s("figures")
  }
  let clean-body()=core-body()
  let cover-letter()=if named{
    field([Date:],m("cover_date"))
    block(width:100%)[Editor-in-Chief, Journal of Lower Genital Tract Disease]
    title()
    s("cover-letter");parbreak()
    signatures()
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
    else{s("bib_manual")}
  }
  let capture(doc,only:false)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<jlgtd-art>])
      if not only{block(width:100%,[#f.supplement #if n!=none{n} #if mode=="complete"{[appears after References.]}else{[is supplied separately.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<jlgtd-art> #if not only{[#if mode=="complete"{[Unnumbered table appears after References.]}else{[An unnumbered table is supplied separately.]}]}])
    if only{
      show heading:set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jlgtd-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<jlgtd-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("jlgtd-note").update(0)
      {
        show footnote:f=>{counter("jlgtd-note").step();context{let n=counter("jlgtd-note").get().first();[#super(numbering("a",n))#metadata((loc:f.location(),table:i,mark:n,body:f.body))<jlgtd-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<jlgtd-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(numbering("a",item.value.mark)) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{
        if label!=none{block(width:100%,label)}

      }
    }
    if not art-only{if p.translated!=none{block(p.translated)};if kind!=table and p.note!=none{block(p.note)};p.footnotes}
  }
  let supp()={
    title();signatures(details:false);heading(numbering:none,[Supplementary Material])
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    if has(s("appendix")){counter(heading).update(0);set heading(supplement:[Appendix],numbering:"A.1");s("appendix")};if has(s("supplementary")){s("supplementary");parbreak()}
    if mode=="supplement"{refs()}
  }
  if mode=="author-details"{details()}
  else if mode=="figures"{capture(clean-body(),only:true);replay(image,graphics:true,art-only:true)}
  else if mode=="tables"{capture(clean-body(),only:true);replay(table)}
  else if mode=="captions"{capture(clean-body(),only:true);heading(numbering:none,[Figure legends]);replay(image);s("figure-legends")}
  else if mode=="supplement"{supp()}
  else if mode=="cover"{cover-letter()}
  else if mode=="graphical-abstract"{
    set page(width:13.28cm,height:5.31cm,margin:0pt,numbering:none)
    show figure:f=>f.body
    if has(s("graphical-abstract")){align(center+horizon,s("graphical-abstract"))}
  }
  else{
    if named{details()}else{title()}
    if named and has(meta.title) and (has(s("abstract"))  or has(s("body"))){pagebreak(weak:true)}
    if m("line_numbers",default:true){set par.line(numbering:"1");abstract()}else{abstract()}
    if has(s("body")) and (has(s("abstract")) ){pagebreak(weak:true)}
    if m("line_numbers",default:true){set par.line(numbering:"1");capture(clean-body())}else{capture(clean-body())}
    declarations()
    if has(s("abbreviations")){pagebreak(weak:true);part("abbreviations",[List of abbreviations and acronyms])}
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
    context if mode=="complete" and (query(<jlgtd-art>).any(m=>m.value.kind==image) or has(s("figure-legends"))){pagebreak(weak:true);heading(numbering:none,[Figure Legends]);replay(image,graphics:true);s("figure-legends")}
    context if mode=="complete" and query(<jlgtd-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
    if mode=="main" and has(s("figure-legends")){[Figure legends are supplied separately.];parbreak()}
    if mode=="main" and has(s("graphical-abstract")){[Graphical abstract is supplied separately.];parbreak()}
    if mode=="complete"{
      if has(s("appendix")) or has(s("supplementary")){pagebreak(weak:true);supp()}
      if has(s("graphical-abstract")){pagebreak(weak:true);part("graphical-abstract",[Graphical abstract])}
      if named and has(s("cover-letter")){pagebreak(weak:true);cover-letter()}
    }else{
      
      if has(s("appendix")) or has(s("supplementary")){[Supplementary material is supplied separately.];parbreak()}
    }
  }
}

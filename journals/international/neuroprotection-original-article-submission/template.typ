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
  let inline-table=false
  let lead=8.7pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:if mode=="figures"{none}else{"1"},number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:3):set text(style:"italic")
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Figure])
  set footnote.entry(separator:none)
  show footnote.entry:e=>context if not query(<uo-table-note>).any(x=>x.value.loc==e.note.location()) and not query(<uo-source-note>).any(x=>x.value==e.note.location()){e}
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
        #a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}
        #if details and has(a.at("orcid",default:"")){[ (ORCID: #a.orcid)]}
        #if details and has(a.at("present_address",default:"")){[ (Present address: #a.present_address)]}
       ]).join([, ]);parbreak()
    }
    if details{
      for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{c=authors.slice(0,calc.min(1,authors.len()))}
      for (i,a) in c.enumerate(){field(if i==0{[Corresponding author:]}else{[Additional author contact:]},a.name);field([Email:],a.at("email",default:""))}
      field([Address:],m("correspondence_address"));field([Telephone:],m("correspondence_phone"));
    }
  }
  let details()={
    title();signatures();field([Running title:],m("running_title"))
    if named{part("affiliation-addresses",[Affiliation addresses]);part("author-note",[Author notes])}
  }
  let abstract()={
    if has(s("abstract")) or ("background","methods","results","conclusion").any(k=>has(s("abstract-"+k))){
      heading(numbering:none,[Abstract]);s("abstract");parbreak()
      for (k,l) in (("background",[Backgrounds:]),("methods",[Methods:]),("results",[Results:]),("conclusion",[Conclusion:])){field(l,s("abstract-"+k))}
    }
    if has(safe("trial-registration")){field([Trial registration:],safe("trial-registration"))}
    if has(s("highlights-significant")) or has(s("highlights-advances")){
      heading(numbering:none,[Highlights])
      field([Significant findings of the study:],s("highlights-significant"))
      field([What this study adds to advances in basic, translational or clinical neuroscience:],s("highlights-advances"))
    }
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join(", "))}
  }
  let declarations()={
    if named and (has(s("acknowledgements")) or has(s("funding")) or has(s("funding-role")) or m("funding_status")=="none"){
      heading(numbering:none,[Acknowledgments]);s("acknowledgements");parbreak()
      field([Funding:],s("funding"));field([Role of sponsor:],s("funding-role"))
      if m("funding_status")=="none" and not has(s("funding")){[No funding was received.];parbreak()}
    }
    if not named{part("funding-blind",[Funding]);part("funding-role-blind",[Role of sponsor])}
    let ds=(("conflict-of-interest",[Conflict of Interests]),("ethics",[Ethical Statement]),("consent",[Informed Consent]),("consent-publication",[Consent for Publication]),("author-contributions",[Author Contribution]))
    if named or ds.any(x=>has(safe(x.first()))){
      heading(numbering:none,[Disclosure])
      for (k,l) in ds{
        let v=safe(k)
        if has(v){heading(level:2,numbering:none,l);v;parbreak()}
        else if named and k=="conflict-of-interest" and m("conflict_status")=="none"{heading(level:2,numbering:none,l);[The authors declare no conflicts of interest.];parbreak()}
        else if named and k=="conflict-of-interest"{heading(level:2,numbering:none,l)}
      }
    }
    if has(safe("ai-writing")){heading(numbering:none,[Disclosure of AI-assisted writing]);safe("ai-writing");parbreak()}
    if has(safe("data-availability")){heading(numbering:none,[Data Availability]);safe("data-availability");parbreak()}
  }
  let core-body()={
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let methods=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","methodology","material and methods"))
    
    let ai()=if has(safe("ai-disclosure")){heading(level:2,numbering:none,[Use of artificial intelligence in research]);safe("ai-disclosure");parbreak()}
    if methods!=none{
      let next=nodes.slice(methods+1).position(e=>e.func()==heading and e.depth==1)
      let end=if next==none{nodes.len()}else{methods+1+next}
      nodes.slice(0,methods+1).join()
      nodes.slice(methods+1,end).join()
      ai()
      nodes.slice(end).join()
    }else{
      nodes.join();parbreak()
      ai()
    }
    s("tables");s("figures")
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
    else{set par(leading:lead,spacing:lead);s("bib_manual")}
  }
  let capture(doc,only:false)={
    show:oni-figures
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<uo-source-note>]);if not only{[(#f.body)]}}
    let sel=if only or not inline-table{figure.where(kind:image).or(figure.where(kind:table))}else{figure.where(kind:image)}
    show sel:f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<uo-art>])
      if not only{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==image and mode!="complete"{[is supplied separately.]}else{[appears after References.]}])}
    }
    show table:t=>if not only and inline-table{t}else{pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<uo-art> #if not only{[Unnumbered table appears after References.]}])}
    if only{
      show heading:set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<uo-source-note>])}
      doc
    }else{doc}
  }
  let note-mark(n)={
    let marks=("a","b","c","d","e","f")
    marks.at(calc.rem(n - 1,marks.len())) * (calc.floor((n - 1)/marks.len())+1)
  }
  let replay(kind,graphics:false,art-only:false,legends-only:false)=context for (i,p) in query(<uo-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table and legends-only{if label!=none{block(width:100%,label)}}else if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("uo-note").update(0)
      {
        show footnote:f=>{counter("uo-note").step();context{let n=counter("uo-note").get().first();[#super(note-mark(n))#metadata((loc:f.location(),table:i,mark:n,body:f.body))<uo-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<uo-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(note-mark(item.value.mark)) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{
        if label!=none{block(width:100%,label)}

      }
    }
    if not art-only and not (kind==table and legends-only){if p.translated!=none{block(p.translated)};if kind!=table and p.note!=none{block(p.note)};p.footnotes}
  }
  let appendix-content()=if has(s("appendix")){
    heading(numbering:none,[Appendix])
    set heading(numbering:"A.1",supplement:[Appendix])
    counter(heading).update(0)
    s("appendix")
  }
  let clean-body()={core-body();appendix-content()}
  let supp()={
    title();heading(numbering:none,[Supplementary Material])
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    if has(s("supplementary")){s("supplementary");parbreak()}
    if mode=="supplement"{refs()}
  }
  let ga()={
    set page(numbering:none)
    if has(s("graphical-abstract")){show figure:f=>f.body;block(width:100%,align(center,block(width:50mm,height:60mm,s("graphical-abstract"))))}
    if has(s("graphical-abstract-text")){s("graphical-abstract-text");parbreak()}
  }
  if mode=="author-details"{details()}
  else if mode=="figures"{capture(clean-body(),only:true);replay(image,graphics:true)}
  else if mode=="tables"{capture(clean-body(),only:true);replay(table)}
  else if mode=="captions"{capture(clean-body(),only:true);heading(numbering:none,[Figure legends]);replay(image);s("figure-legends")}
  else if mode=="supplement"{supp()}
  else if mode=="graphical-abstract"{ga()}
  else if mode=="cover-letter"{if named{title();signatures();part("cover-letter",[Cover letter])}}
  else{
    if named{details();if has(meta.title){pagebreak(weak:true)}}
    title()
    part("abbreviations",[Abbreviations])
    abstract()
    
    capture(clean-body());declarations()
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
    context if query(<uo-art>).any(m=>m.value.kind==table) {pagebreak(weak:true);replay(table)}
    context if query(<uo-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true);heading(numbering:none,[Figure Legends]);replay(image);s("figure-legends")
    }
    part("supplementary-description",[Supporting information])
    if mode=="complete"{
      context if query(<uo-art>).any(m=>m.value.kind==image){pagebreak(weak:true);replay(image,graphics:true,art-only:true)}
      if has(s("supplementary")){pagebreak(weak:true);supp()}
      if has(s("graphical-abstract")) or has(s("graphical-abstract-text")){pagebreak(weak:true);ga()}
      if named and has(s("cover-letter")){pagebreak(weak:true);part("cover-letter",[Cover letter])}
    }else{
      if has(s("supplementary")){[Supporting information is supplied separately.];parbreak()}
      if has(s("graphical-abstract")) or has(s("graphical-abstract-text")){[Graphical abstract and its summary are supplied separately.];parbreak()}
    }
  }
}

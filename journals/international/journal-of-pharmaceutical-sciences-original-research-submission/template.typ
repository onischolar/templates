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
  let lead=6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:if mode=="figures"{none}else{"1"},number-align:bottom+center)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:8pt) if mode=="main" and m("line_numbers",default:true)
  show selector(raw).or(figure,footnote.entry):set par.line(numbering:none)
  set text(font:("Helvetica",)+latin-sans,size:10pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:10pt)
  show heading.where(level:3):set text(style:"italic")
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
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
        #if details and has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}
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
    title();signatures();if named{part("affiliation-addresses",[Affiliation addresses]);part("author-note",[Author notes])}
    part("abbreviations",[Abbreviations]);part("print-colour",[Colour in print])
  }
  let abstract()={
    part("abstract",[Abstract]);field([Clinical trial registration:],safe("trial-registration"))
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
  }
  let declarations()={
    if has(safe("funding")) or (named and m("funding_status")=="none"){
      heading(numbering:none,[Acknowledgments])
      if named and has(s("acknowledgements")){s("acknowledgements");parbreak()}
      strong[Funding:] 
      if has(safe("funding")){safe("funding")}else{[This research did not receive any specific grant from funding agencies in the public, commercial, or not-for-profit sectors.]}
      parbreak()
    }
    if named and has(s("acknowledgements")) and not (has(safe("funding")) or m("funding_status")=="none"){part("acknowledgements",[Acknowledgments])}
    if has(safe("funding-role")){field([Role of the funder:],safe("funding-role"))}
    if has(safe("author-contributions")){heading(numbering:none,[CRediT authorship contribution statement]);safe("author-contributions");parbreak()}
    if has(safe("conflict-of-interest")) or (named and m("conflict_status")=="none"){
      heading(numbering:none,[Declarations of interest])
      if has(safe("conflict-of-interest")){safe("conflict-of-interest")}else{[None.]}
      parbreak()
    }
    if has(safe("data-availability")){heading(numbering:none,[Data availability]);safe("data-availability");parbreak()}
    if has(safe("ai-writing")){heading(numbering:none,[Declaration of generative AI and AI-assisted technologies in the manuscript preparation process]);safe("ai-writing");parbreak()}
    if named and has(s("reviewer-suggestions")){[Reviewer suggestions are supplied in the submission system.];parbreak()}
  }
  let core-body()={
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let methods=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","methodology","material and methods"))
    let ethics()=if has(safe("ethics")) or has(safe("consent")){heading(level:2,numbering:none,[Ethical considerations]);field([Ethics approval:],safe("ethics"));field([Informed consent:],safe("consent"))}
    let ai()=if has(safe("ai-disclosure")){heading(level:2,numbering:none,[Use of artificial intelligence in the research]);safe("ai-disclosure");parbreak()}
    if methods!=none{
      let next=nodes.slice(methods+1).position(e=>e.func()==heading and e.depth==1)
      let end=if next==none{nodes.len()}else{methods+1+next}
      nodes.slice(0,methods+1).join()
      nodes.slice(methods+1,end).join()
      ethics();ai()
      nodes.slice(end).join()
    }else{
      nodes.join();parbreak()
      ethics();ai()
    }
    s("tables");s("figures")
  }
  let clean-body()=core-body()
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:13pt,entry-spacing:13pt)}
    else{set par(leading:13pt,spacing:13pt);s("bib_manual")}
  }
  let capture(doc,only:false)={
    show:oni-figures
    let sel=if only or not inline-table{figure.where(kind:image).or(figure.where(kind:table))}else{figure.where(kind:image)}
    show sel:f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<uo-art>])
      if not only{block(width:100%,[#f.supplement #if n!=none{n} #if mode!="complete"{[is supplied separately.]}else{[appears after References.]}])}
    }
    show table:t=>if not only and inline-table{t}else{pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<uo-art> #if not only{[Unnumbered table is supplied separately.]}])}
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
        show footnote:f=>{counter("uo-note").step();context{let n=counter("uo-note").get().first();[#super(emph(note-mark(n)))#metadata((loc:f.location(),table:i,mark:n,body:f.body))<uo-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<uo-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(emph(note-mark(item.value.mark))) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{
        if label!=none{block(width:100%,label)}

      }
    }
    if not art-only and not (kind==table and legends-only){if p.translated!=none{block(p.translated)};if kind!=table and p.note!=none{block(p.note)};p.footnotes}
  }
  let appendix-content()={
    let doc=s("appendix")
    if has(doc){
      heading(numbering:none,[Appendix])
      set heading(numbering:"A.1",supplement:[Appendix])
      counter(heading).update(0)
      let nodes=doc.at("children",default:(doc,))
      let current=0
      if not nodes.any(e=>e.func()==heading and e.depth==1){heading(numbering:none,[Appendix A]);current=1}
      for e in nodes{
        if e.func()==heading and e.depth==1{
          current+=1
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          e
        }else{
          let letter=calc.max(1,current)
          show figure.where(kind:image).or(figure.where(kind:table)):set figure(numbering:n=>numbering("A.1",letter,n))
          set math.equation(numbering:n=>[(#numbering("A.1",letter,n))])
          e
        }
      }
    }
  }
  let supp()={
    title();signatures(details:false);heading(numbering:none,[Supplementary Material])
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    if has(s("supplementary")){s("supplementary");parbreak()}
    if mode=="supplement"{refs()}
  }
  if mode=="author-details"{details()}
  else if mode=="figures"{capture(clean-body(),only:true);capture(appendix-content(),only:true);replay(image,graphics:true)}
  else if mode=="tables"{capture(clean-body(),only:true);capture(appendix-content(),only:true);replay(table)}
  else if mode=="captions"{capture(clean-body(),only:true);capture(appendix-content(),only:true);heading(numbering:none,[Figure legends]);replay(image);s("figure-legends")}
  else if mode=="supplement"{supp()}
  else if mode=="appendix"{title();appendix-content()}
  else if mode=="cover-letter"{if named{details();part("cover-letter",[Cover letter]);part("reviewer-suggestions",[Reviewer suggestions])}}
  else if mode=="highlights"{part("highlights",[Highlights])}
  else if mode=="graphical-abstract"{part("graphical-abstract",[Graphical abstract])}
  else if mode=="declaration"{if named{title();signatures();heading(numbering:none,[Declaration of interest]);if has(s("conflict-of-interest")){s("conflict-of-interest")}else if m("conflict_status")=="none"{[Declarations of interest: none.]}}}
  else{
    if named{details()}else{title();part("abbreviations",[Abbreviations])}
    abstract()
    
    capture(clean-body());declarations()
    if has(s("appendix")) and mode!="complete"{[Appendix is supplied separately.];parbreak()}
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
    context if query(<uo-art>).any(m=>m.value.kind==table) and mode=="complete"{pagebreak(weak:true);replay(table)}
    context if mode=="complete" and (query(<uo-art>).any(m=>m.value.kind==image) or has(s("figure-legends"))){
      pagebreak(weak:true);heading(numbering:none,[Figure Legends]);replay(image);s("figure-legends")
    }
    context if query(<uo-art>).any(m=>m.value.kind==image) and mode=="complete"{pagebreak(weak:true);replay(image,graphics:true)}
    if mode=="main" and has(s("figure-legends")){[Figure legends are supplied separately.];parbreak()}
    part("supplementary-description",[Supporting information])
    if mode=="complete"{
      if has(s("supplementary")){pagebreak(weak:true);supp()}
      if has(s("appendix")){pagebreak(weak:true);appendix-content()}
      if named and (has(s("cover-letter")) or has(s("reviewer-suggestions"))){pagebreak(weak:true);part("cover-letter",[Cover letter]);part("reviewer-suggestions",[Reviewer suggestions])}
      if has(s("highlights")){pagebreak(weak:true);part("highlights",[Highlights])}
      if has(s("graphical-abstract")){pagebreak(weak:true);part("graphical-abstract",[Graphical abstract])}
    }else{
      if has(s("supplementary")){[Supporting information is supplied separately.];parbreak()}
      if named and has(s("cover-letter")){[The cover letter is supplied separately.];parbreak()}
      if has(s("highlights")){[Highlights are supplied separately.];parbreak()}
      if has(s("graphical-abstract")){[Graphical abstract is supplied separately.];parbreak()}
    }
  }
}

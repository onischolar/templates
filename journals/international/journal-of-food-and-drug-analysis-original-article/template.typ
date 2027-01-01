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
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:2.5cm,numbering:if mode=="figures"{none}else{"1"},number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set par.line(numbering:if m("line_numbers",default:true) and mode in ("main","complete"){"1"}else{none},numbering-scope:"document",number-clearance:8pt)
  set heading(numbering:none)
  show table:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  show heading:set text(weight:"regular",style:"italic",size:14pt)
  show heading.where(level:1):h=>{pagebreak(weak:true);h}
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3):set text(size:12pt,style:"italic")
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set text(size:10pt)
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
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,text(size:16pt,weight:"bold",meta.title))}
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
      field([Address:],m("correspondence_address"));field([Telephone:],m("correspondence_phone"));field([Fax:],m("correspondence_fax"))
    }
  }
  let details()={
    block([Original Article]);title();signatures();if named{field([Author notes:],s("author-note"))}
  }
  let abstract()={
    if has(s("abstract")){heading(numbering:none,[Abstract]);s("abstract");parbreak()}
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.sorted(key:lower).join("; "))}
  }
  let declarations()={
    let conflict=if has(safe("conflict-of-interest")){safe("conflict-of-interest")}else if named and m("conflict_status")=="none"{[The authors declare no conflicts of interest.]}
    let fund=if has(safe("funding")){safe("funding")}else if named and m("funding_status")=="none"{[No funding or support was received.]}
    if has(conflict){heading(numbering:none,[Conflicts of Interest Statement]);conflict;parbreak()}
    if has(fund){heading(numbering:none,[Funding/Support Statement]);fund;parbreak()}
    if named and has(s("acknowledgements")){part("acknowledgements",[Acknowledgments])}
    if has(safe("data-availability")){heading(numbering:none,[Data Availability]);safe("data-availability")}
    if has(safe("ai-writing")){heading(numbering:none,[AI Use Declaration]);safe("ai-writing")}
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
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)}
    else{set par(leading:15.6pt,spacing:15.6pt);s("bib_manual")}
  }
  let capture(doc,only:false)={
    show:oni-figures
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
    }else{show footnote:f=>context{pdf.artifact([#metadata(f.location())<uo-source-note>]);[ (#f.body)]};doc}
  }
  let note-mark(n)={
    numbering("a",n)
  }
  let replay(kind,graphics:false,art-only:false,legends-only:false)=context for (i,p) in query(<uo-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[#p.supplement #p.n. #p.title]}else{p.title}
    if kind==table and legends-only{if label!=none{block(width:100%,text(size:10pt,label))}}else if kind==table{
      if label!=none{block(width:100%,sticky:true,text(size:10pt,label))}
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
        if label!=none{block(width:100%,text(size:10pt,label))}

      }
    }
    if not art-only and not (kind==table and legends-only){if p.translated!=none{block(p.translated)};if kind!=table and p.note!=none{block(p.note)};p.footnotes}
  }
  let appendix-content()={
    let doc=s("appendix")
    if has(doc){
      set heading(numbering:(..n)=>if n.pos().len()==1{[Appendix #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())},supplement:[Appendix])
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
  else if mode=="graphical-abstract"{set page(numbering:none);set figure(numbering:none);s("graphical-abstract")}
  else if mode=="cover-letter"{if named{details();part("cover-letter",[Cover Letter]);part("writing-assistance",[Disclosures of writing assistance]);part("related-papers",[Related manuscripts])}}
  else if mode=="author-statement"{if named{details();part("author-contributions",[Authors’ contributions]);part("conflict-of-interest",[Conflicts of interest])}}
  else{
    {set par.line(numbering:none);details()}
    if ("abstract","body").any(k=>has(s(k))){pagebreak(weak:true)}
    abstract()
    
    capture(clean-body());if has(s("appendix")){capture(appendix-content())};declarations()
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
    context if query(<uo-art>).any(m=>m.value.kind==table) {pagebreak(weak:true);replay(table)}
    context if query(<uo-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none,[Figure Legends]);set par(leading:15.6pt);replay(image);s("figure-legends")}
    context if query(<uo-art>).any(m=>m.value.kind==image) and mode=="complete"{pagebreak(weak:true);replay(image,graphics:true)}
    if mode=="complete"{
      if has(s("supplementary")){pagebreak(weak:true);supp()}
      if has(s("graphical-abstract")){pagebreak(weak:true);heading(numbering:none,[Graphical Abstract]);s("graphical-abstract")}
      if named and (has(s("cover-letter")) or has(s("writing-assistance")) or has(s("related-papers"))){pagebreak(weak:true);part("cover-letter",[Cover Letter]);part("writing-assistance",[Disclosures of writing assistance]);part("related-papers",[Related manuscripts])}
      if named and has(s("author-contributions")){part("author-contributions",[Authors’ contributions])}
    }else{
      if has(s("supplementary")){[Supporting information is supplied separately.];parbreak()}
      if has(s("graphical-abstract")){[Graphical abstract is supplied separately as an image.];parbreak()}
      if named and (has(s("cover-letter")) or has(s("writing-assistance")) or has(s("related-papers"))){[The cover letter and related manuscripts are supplied separately.];parbreak()}
      if named and has(s("author-contributions")){[The authorship statement is supplied separately.];parbreak()}
    }
  }
}

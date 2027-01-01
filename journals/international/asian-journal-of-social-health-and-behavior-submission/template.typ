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
  let article=m("article_type",default:"original")
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:2.5cm,numbering:if mode=="figures"{none}else{"1"},number-align:bottom+center)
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
  set footnote.entry(separator:none)
  show footnote.entry:e=>context if not query(<medknow-table-note>).any(x=>x.value.loc==e.note.location()) and not query(<medknow-source-note>).any(x=>x.value==e.note.location()){e}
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
      field([Address:],m("correspondence_address"));field([Telephone:],m("correspondence_phone"));part("author-credentials",[Authors’ degrees and positions]);field([Fax:],m("correspondence_fax"))
    }
  }
  let details()={
    title();field([Article type:],(original:[Original Article],case:[Case Report],review:[Review Article],letter:[Letter to the Editor]).at(article));signatures()
    if named{
      field([Running title:],m("short_title"));field([Text word count:],m("text_word_count"));field([Abstract word count:],m("abstract_word_count"));field([Total pages:],m("page_count"));field([Tables:],m("table_count"));field([Figures:],m("figure_count"))
      part("author-note",[Author notes]);part("meeting-presentation",[Previous meeting presentation]);part("prior-publication",[Related reports and manuscript submissions]);part("guarantor",[Guarantor]);part("author-approval",[Authors’ approval and authorship criteria])
      part("trial-registration",[Clinical trial registration]);part("author-contributions",[Contributors’ credits]);part("intro-discussion-word-count",[Introduction and Discussion word count]);part("data-availability",[Data Availability Statement]);part("ethics",[Institutional Review Board Statement]);part("consent",[Informed Consent Statement]);part("review-expertise",[Review experience]);part("permissions",[Permissions])
      part("acknowledgements",[Acknowledgments]);if has(safe("funding")){part("funding",[Financial and material support])}else if m("funding_status")=="none"{field([Financial and material support:],[None.])}
      if has(safe("conflict-of-interest")){part("conflict-of-interest",[Conflicts of interest])}else if m("conflict_status")=="none"{field([Conflicts of interest:],[None.])}
    }
  }
  let abstract()={
    let parts=(("abstract-background",[Background]),("abstract-objectives",[Aim]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
    if article=="letter" and mode!="complete" {
      if ("abstract","abstract-background","abstract-objectives","abstract-methods","abstract-results","abstract-conclusions").any(k=>has(s(k))){block[Letters to the Editor do not include an abstract.]}
      if meta.keywords_list.len()>0{block[Letters to the Editor do not include keywords.]}
      return
    }
    if has(s("abstract")) or parts.any(p=>has(s(p.first()))) or has(s("abstract-settings-design")) or has(s("abstract-statistical-analysis")){
      heading(numbering:none,[Abstract]);if has(s("abstract")){s("abstract");parbreak()}
      for (k,l) in parts{
        if k=="abstract-methods"{
          let v=(s("abstract-settings-design"),s(k),s("abstract-statistical-analysis")).filter(has).join([ ])
          if has(v){if article=="original"{field([#l:],v)}else{v;parbreak()}}
        }else if has(s(k)){if article=="original"{field([#l:],s(k))}else{s(k);parbreak()}}
      }
    }

    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))};part("key-messages",[Key Messages])
  }
  let declaration(k,label)=if has(safe(k)){heading(numbering:none,label);safe(k);parbreak()}
  let declarations()={
    if not named{declaration("data-availability",[Data sharing statement])}
    if not named{declaration("funding",[Financial and material support]);declaration("conflict-of-interest",[Conflicts of interest])}
    if has(safe("ai-disclosure")){declaration("ai-disclosure",[Declaration of Generative AI and AI-Assisted Technologies in the Writing Process])}
    else if m("ai_status")=="none"{heading(numbering:none,[Declaration of Generative AI and AI-Assisted Technologies in the Writing Process]);[No generative AI or AI-assisted technologies were used to prepare this manuscript.];parbreak()}
    declaration("supplementary-link",[Supplementary Materials])
  }
  let core-body()={
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let methods=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","methodology","material and methods"))
    let ai()=if has(safe("ai-methods")){heading(level:2,numbering:none,[Use of artificial intelligence in the research]);safe("ai-methods");parbreak()}
    let ethics()={
      let approval=if has(safe("ethics-main")){safe("ethics-main")}else{safe("ethics")}
      let consent=if has(safe("consent-main")){safe("consent-main")}else{safe("consent")}
      if has(approval) or has(consent){heading(numbering:none,[Ethical considerations]);field([Ethical approval:],approval);field([Consent:],consent)}
      if named{part("trial-registration",[Clinical trial registration])}
    }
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
  let cover-letter()=if named{
    block(width:100%)[Editor-in-Chief, Asian Journal of Social Health and Behavior]
    title()
    s("cover-letter");parbreak();part("reviewer-suggestions",[Suggested reviewers])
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
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<medknow-art>])
      if not only{block(width:100%,[#f.supplement #if n!=none{n} #if mode=="complete" or f.kind==table{[appears after References.]}else{[is supplied separately.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<medknow-art> #if not only{[Unnumbered table appears after References.]}])
    if only{
      show heading:set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<medknow-source-note>])}
      doc
    }else{doc}
  }
  let note-mark(n)={
    let marks=("*","†","‡","§","||","¶")
    marks.at(calc.rem(n - 1,marks.len())) * (calc.floor((n - 1)/marks.len())+1)
  }
  let replay(kind,graphics:false,art-only:false,legends-only:false)=context for (i,p) in query(<medknow-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table and legends-only{if label!=none{block(width:100%,label)}}else if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("medknow-note").update(0)
      {
        show footnote:f=>{counter("medknow-note").step();context{let n=counter("medknow-note").get().first();[#super(note-mark(n))#metadata((loc:f.location(),table:i,mark:n,body:f.body))<medknow-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<medknow-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(note-mark(item.value.mark)) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{
        if label!=none{block(width:100%,label)}

      }
    }
    if not art-only and not (kind==table and legends-only){if p.translated!=none{block(p.translated)};if kind!=table and p.note!=none{block(p.note)};p.footnotes}
  }
  let supp()={
    title();signatures(details:false);heading(numbering:none,[Supplementary Material])
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    if has(s("supplementary")){s("supplementary");parbreak()}
    part("supplementary-references",[Supplementary references])
    if mode=="supplement"{refs()}
  }
  if mode=="author-details"{if named{cover-letter();pagebreak(weak:true)};details()}
  else if mode=="figures"{capture(clean-body(),only:true);capture(s("appendix"),only:true);replay(image,graphics:true,art-only:true)}
  else if mode=="tables"{capture(clean-body(),only:true);capture(s("appendix"),only:true);replay(table)}
  else if mode=="captions"{capture(clean-body(),only:true);capture(s("appendix"),only:true);heading(numbering:none,[Figure legends]);replay(image);s("figure-legends")}
  else if mode=="supplement"{supp()}
  else if mode=="cover"{cover-letter()}

  else{
    if named{if mode=="complete" and has(s("cover-letter")){cover-letter();pagebreak(weak:true)};details();if mode=="complete" and has(meta.title){pagebreak(weak:true);title()}}else{title()}
    if article=="letter"{[Dear Editor,];parbreak()}
    abstract()
    
    capture(clean-body());declarations();if has(s("appendix")){counter(heading).update(0);set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{[Appendix #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())});capture(s("appendix"))}
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
    context if query(<medknow-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
    context if query(<medknow-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none,[Figure Legends]);replay(image,graphics:mode=="complete");s("figure-legends")}
    if mode=="complete"{
      if has(s("supplementary")) or has(s("supplementary-references")){pagebreak(weak:true);supp()}


    }else{
      
      if has(s("supplementary")) or has(s("supplementary-references")){[Supplementary material is supplied separately for peer review and deposited in a public repository for publication.];parbreak()}

    }
  }
}

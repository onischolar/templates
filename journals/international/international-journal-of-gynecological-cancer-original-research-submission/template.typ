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
  let mode=m("document_mode",d:"main")
  let initial=m("submission_stage",d:"initial")=="initial"
  let lead=15.6pt
  let safe(k)=s(if named{k}else{k+"-blind"})
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:12pt,first-line-indent:0pt,justify:false)
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if m("line_numbers",d:false)
  show figure:set par.line(numbering:none)
  show raw:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  set table(inset:(x:5pt,y:5pt),align:left+top)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  set figure.caption(separator:[. ])
  show footnote.entry:e=>context if not query(<ijgc-table-note>).any(x=>x.value.loc==e.note.location()) and not query(<ijgc-source-note>).any(x=>x.value==e.note.location()){e}
  set footnote.entry(separator:none)
  let field(label,v)=if has(v){[*#label:* #v];parbreak()}
  let part(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let title()=block(width:100%,below:lead,sticky:true,strong(meta.title))
  let signatures()=if named{
    if authors.len()>0{authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}]).join([, ]);parbreak()}
    for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
    for a in authors {
      if has(a.at("email",default:"")){field([Email (#a.name)],a.email)}
    }
    for a in authors.filter(a=>a.at("corresponding",default:false)){field([Corresponding author],a.name)}
    for a in authors{if has(a.at("orcid",default:"")){field([ORCID (#a.name)],a.orcid)}}
    field([Correspondence address],m("correspondence_address"));field([Telephone],m("correspondence_phone"))

  }
  let details()={
    title();signatures();field([Word count],m("word_count"));field([Abstract word count],m("abstract_word_count"));field([Figures/tables],m("artwork_count"))
  }
  let abstract()={
    let pairs=(("abstract-objective",[Objective]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusion]))
    if has(s("abstract")) or pairs.any(p=>has(s(p.first()))){
      heading(numbering:none,[Abstract]);if has(s("abstract")){s("abstract");parbreak()};for (k,l) in pairs{field(l,s(k))}
    }
    if has(s("trial-registration")){field([Trial registration],s("trial-registration"))}
    if meta.keywords_list.len()>0{field([Keywords],meta.keywords_list.join("; "))}
  }
  let key-messages()={
    let pairs=(("key-known",[What is already known on this topic]),("key-adds",[What this study adds]),("key-impact",[How this study might affect research, practice or policy]))
    if pairs.any(p=>has(s(p.first()))){block(breakable:false,width:100%,{heading(numbering:none)[Key messages];for (k,l) in pairs{if has(s(k)){field(l,s(k))}}})}
  }
  let method-statements()={
    if has(safe("ethics")){field([Ethical approval],safe("ethics"))}
    if has(safe("consent")){field([Informed consent],safe("consent"))}
    if has(safe("data-analysis-statement")){field([Independent data analysis],safe("data-analysis-statement"))}

  }
  let declarations()={
    if has(safe("funding")){heading(numbering:none)[Funding];safe("funding");parbreak()}
    if named{part("author-contributions",[CRediT author contributions]);part("data-responsibility",[Data responsibility])}
    if has(safe("conflict-of-interest")){heading(numbering:none)[Declaration of competing interests];safe("conflict-of-interest");parbreak()}
    if has(safe("data-availability")){heading(numbering:none)[Data availability statement];safe("data-availability");parbreak()}
    if named{part("acknowledgements",[Acknowledgments])}
    if has(safe("ai-disclosure")){heading(numbering:none,[Declaration of generative AI and AI-assisted technologies in the writing process]);safe("ai-disclosure");parbreak()}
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
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<ijgc-art>])
      if not only and markers{block(width:100%,[#f.supplement #if n!=none{n} #if initial or mode=="complete"{[follows at the end of this manuscript.]}else{[supplied separately.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<ijgc-art> #if not only and markers{if initial or mode=="complete"{[Unnumbered table follows in the tables section.]}else{[Unnumbered table is supplied separately.]}}])
    if only{
      set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<ijgc-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<ijgc-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("ijgc-note").update(0)
      {
        show footnote:f=>{counter("ijgc-note").step();context{let n=numbering("a",counter("ijgc-note").get().first());[#super(n)#metadata((loc:f.location(),table:i,mark:n,body:f.body))<ijgc-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<ijgc-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(item.value.mark) #item.value.body])}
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
  let discussion-parts=(("discussion-summary",[Summary of Main Results]),("discussion-literature",[Results in the Context of Published Literature]),("discussion-strengths",[Strengths and Weaknesses]),("discussion-implications",[Implications for Practice and Future Research]))
  let sections(only:false)={
    let doc=s("body");let body=if has(doc){doc.at("children",default:(doc,))}else{()}
    let title(e)=if e.func()==heading{lower(number-text(e.body))}else{""}
    let is-head(e,n)=e.func()==heading and e.depth==n
    let cuts=range(body.len()).filter(i=>is-head(body.at(i),1))
    let emit-disc=discussion-parts.any(p=>has(s(p.first())))
    let seen-disc=false;let seen-method=false
    let start=if cuts.len()>0{cuts.first()}else{body.len()}
    capture(body.slice(0,start).join(),only:only)
    for (i,c) in cuts.enumerate(){
      let end=cuts.at(i+1,default:body.len());let h=body.at(c);let label=title(h)
      if label in ("conclusion","conclusions") and not seen-disc and emit-disc{
        if not only{heading(numbering:none)[Discussion]}
        for (k,l) in discussion-parts{if has(s(k)){if not only{heading(level:2,numbering:none,l)};capture(s(k),only:only)}}
        seen-disc=true
      }
      capture(h,only:only)
      let block-items=body.slice(c+1,end)
      if label in ("methods","materials and methods","methodology"){
        capture(block-items.join(),only:only);if not only{method-statements()};seen-method=true
      }else if label=="discussion"{
        seen-disc=true
        let subs=range(block-items.len()).filter(j=>is-head(block-items.at(j),2))
        let prefix=if subs.len()>0{subs.first()}else{block-items.len()}
        capture(block-items.slice(0,prefix).join(),only:only)
        let groups=subs.enumerate().map(p=>{let (j,at)=p;let stop=subs.at(j+1,default:block-items.len());(head:block-items.at(at),items:block-items.slice(at+1,stop))})
        let known=discussion-parts.map(p=>lower(number-text(p.last())))
        for (k,l) in discussion-parts{
          let matching=groups.filter(g=>title(g.head)==lower(number-text(l)))
          if matching.len()>0 or has(s(k)){
            if matching.len()>0{capture(matching.first().head,only:only)}else if not only{heading(level:2,numbering:none,l)}
            if has(s(k)){capture(s(k),only:only)}
            for g in matching{capture(g.items.join(),only:only)}
          }
        }
        for g in groups.filter(g=>title(g.head) not in known){capture(g.head,only:only);capture(g.items.join(),only:only)}
      }else{capture(block-items.join(),only:only)}
    }
    if not seen-method and not only and ("ethics","consent","data-analysis-statement").any(k=>has(safe(k))){heading(numbering:none)[Methods declarations];method-statements()}
    if not seen-disc and emit-disc{if not only{heading(numbering:none)[Discussion]};for (k,l) in discussion-parts{if has(s(k)){if not only{heading(level:2,numbering:none,l)};capture(s(k),only:only)}}}
  }
  let collect()={sections(only:true);capture({s("tables");s("figures")},only:true)}
  let supplied=has(s("supplementary"))
  let supplement()={
    set heading(numbering:none)
    heading(numbering:none,[Supplementary material])
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    show figure.where(kind:image):set figure(supplement:[Figure],numbering:"S1")
    show figure.where(kind:table):set figure(supplement:[Table],numbering:"S1")
    if has(s("supplementary")){heading(level:2,numbering:none,[Supplementary material]);s("supplementary");parbreak()}
    
  }
  let appendix()=if has(s("appendix")){
    pagebreak(weak:true)
    let material=s("appendix")
    let parts=material.at("children",default:(material,))
    let cuts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).depth==1)
    let count=calc.max(1,cuts.len())
    for i in range(count){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:parts.len())}else{parts.len()}
      counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        set heading(supplement:[Appendix],numbering:(..nums)=>if nums.pos().len()==1{letter}else{letter+"."+nums.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):e=>block(sticky:true,strong([Appendix #letter#if lower(number-text(e.body))!="appendix"{[. #e.body]}]))
        if cuts.len()==0{heading(level:1,[Appendix])}
        parts.slice(start,end).join()
      }
    }
    parbreak()
  }
  let ga()={set figure(numbering:none,supplement:none);part("graphical-abstract",[Graphical abstract])}
  if mode in ("tables","figures"){
    heading(numbering:none,if mode=="tables"{[Tables]}else{[Figures]})
    collect()
    if mode=="tables"{replay(table)}else{replay(image,graphics:true,art-only:true)}
  }else if mode=="highlights"{part("highlights",[Highlights])}
  else if mode=="graphical-abstract"{ga()}
  else if mode=="cover"{title();if named{part("cover-letter",[Cover letter]);part("review-response",[Response to reviewers])}}
  else if mode=="title"{details()}
  else if mode=="supplement"{title();supplement();appendix()}
  else{
    details();abstract();key-messages();sections();capture({s("tables");s("figures")},markers:false);declarations();refs()
    context if query(<ijgc-art>).any(p=>p.value.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true);heading(numbering:none,[Figure legends]);replay(image);s("figure-legends");parbreak()
    }
    if mode=="complete" or initial{
      context if query(<ijgc-art>).any(x=>x.value.kind==table){pagebreak(weak:true);heading(numbering:none,[Tables]);replay(table)}
      context if query(<ijgc-art>).any(x=>x.value.kind==image){pagebreak(weak:true);heading(numbering:none,[Figures]);replay(image,graphics:true,art-only:true)}
    }
    if mode=="complete" {if supplied{pagebreak(weak:true);supplement()};appendix();ga();part("highlights",[Highlights]);if named{part("cover-letter",[Cover letter]);part("review-response",[Response to reviewers])}}
    else{
      if supplied or has(s("appendix")){[Supplementary material is supplied separately.];parbreak()}
      if has(s("graphical-abstract")){[Graphical abstract is supplied separately.];parbreak()}
      if has(s("highlights")){[Highlights are supplied separately.];parbreak()}
      if named and (has(s("cover-letter")) or has(s("review-response"))){[Cover letter and response are supplied separately.];parbreak()}
    }
  }
}

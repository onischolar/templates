#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(table-align:left)
  let has(x)=x not in (none,"",[],[ ],())
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let mode=m("document_part",default:"main")
  let blind=meta.is_blind
  let people=if blind{()}else{m("authors",default:())}
  let safe(k)=s(if blind{k+"-blind"}else{k})
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
  let affiliation(a)=if units(a).len()>0{units(a)}else if has(a.at("affiliation",default:"")){(a.affiliation,)}else{()}
  let orgs=people.map(affiliation).flatten().dedup()
  let marked=people.filter(a=>a.at("corresponding",default:false))
  let fallback=people.find(a=>has(a.at("email",default:"")))
  let contacts=if marked.len()==0 and fallback!=none{(fallback,)}else{marked}
  set document(title:m("title"),author:people.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center+bottom)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(size:11.5pt,style:"italic")
  show heading.where(level:3):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:10.5pt,weight:"regular",style:"italic")
  show heading:set block(above:14pt,below:8.7pt,sticky:true)
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(leading:5pt,spacing:5pt)
  set table(stroke:(x:none,y:.45pt),align:left+top,inset:4pt)
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:4pt)
  set math.equation(numbering:"(1)")
  let field(label,v)=if has(v){block(width:100%,[#strong(label) #v])}
  let sec(k,label)=if has(s(k)){heading(numbering:none,label);s(k)}
  let safe-sec(k,label)=if has(safe(k)){heading(numbering:none,label);safe(k)}
  let title()=if has(m("title")){block(width:100%,below:12pt,sticky:true,text(size:16pt,weight:"bold",m("title")))}
  let author-front()={
    title()
    if people.len()>0{
      block(width:100%,below:8pt,people.map(a=>{
        let marks=affiliation(a).map(u=>numbering("a",orgs.position(x=>x==u)+1))
        [#a.name#if marks.len()>0{super(marks.join(","))}#if a in contacts{super("*")}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}]
      }).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(numbering("a",i+1)) #u])}
      for a in people{
        let details=(a.at("address",default:""),if a not in contacts{a.at("email",default:"")},if has(a.at("orcid",default:"")){[ORCID: #a.orcid]}).filter(has)
        if details.len()>0{block(width:100%,[#a.name: #details.join([; ])])}
      }
      for a in contacts{
        field("Corresponding author:",[#a.name#if has(a.at("email",default:"")){[; #a.email]}])
      }
    }
    if not blind{field("Address:",m("correspondence_address"));field("Telephone:",m("correspondence_phone"))}
  }
  let refs-list()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:6pt,entry-spacing:6pt,hanging-indent:14pt)}
    else{s("bib_manual")}
  }
  let table-content(body)=context{
    let start=here()
    counter("neutral-elsevier-table-note").update(0)
    {
      show footnote:f=>{
        counter("neutral-elsevier-table-note").step()
        context{let mark=numbering("a",counter("neutral-elsevier-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<neutral-elsevier-table-note>]}
      }
      body
    }
    context{
      let ns=query(selector(<neutral-elsevier-table-note>).after(start).before(here()))
      for m in ns{block(width:100%,above:4pt,align(left,[#super(m.value.mark) #m.value.body]))}
      if ns.len()>0{counter(footnote).update(n=>n - ns.len())}
    }
  }
  show footnote.entry:e=>context{if not query(<neutral-elsevier-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  show: oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,align(left,[#strong(p.number) #p.title]));if p.translated!=none{block(width:100%,align(left,p.translated))}}else{p.captions}}
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{table-content(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(width:100%,align(left,p.note))}
    p.footnotes
  })
  let render-appendix() = {
      if has(s("appendix")) {
        let ap=s("appendix")
        let pieces=if ap.has("children"){ap.children}else{(ap,)}
        let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
        for i in range(calc.max(1,starts.len())) {
          let letter=numbering("A",i+1)
          let start=if i==0{0}else{starts.at(i)}
          let stop=starts.at(i+1,default:pieces.len())
          counter(heading).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(figure.where(kind:image)).update(0)
          counter(math.equation).update(0)
          {
            set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
            show heading.where(level:1): h=>block(width:100%,above:14pt,below:8.7pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
            show figure.where(kind:table): set figure(numbering:n=>numbering("A.1",i+1,n))
            show figure.where(kind:image): set figure(numbering:n=>numbering("A.1",i+1,n))
            set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(start,stop).join()
          }
        }
      }
  }
  let record(f)=context{
    let p=oni-parts(f)
    let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:())}else{p}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:v.body,title:v.title,note:v.note,translated:v.translated,footnotes:v.footnotes))<neutral-art>])
  }
  let collect(doc,only:false)={
    show figure.where(kind:image):f=>context{
      record(f)
      if not only{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        block(width:100%,align(left,[#f.supplement #if n!=none{n} is supplied separately.]))
      }
    }
    if only{
      show figure.where(kind:table):record
      show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:()))<neutral-art>])
      show heading:set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      pdf.artifact(doc)
    }else{doc}
  }
  show footnote.entry:e=>context{if not query(<source-note>).any(m=>m.value==e.note.location()) and not query(<neutral-elsevier-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let caption(x)=if x.n!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}else{x.title}
  let replay(kind,legends:false,art-only:false)=context{
    let items=query(<neutral-art>).map(m=>m.value).filter(v=>v.kind==kind)
    for (i,x) in items.enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      let cap=caption(x)
      if kind==table{
        if cap!=none{block(width:100%,below:6pt,sticky:true,cap)}
        table-content(x.body)
      }else if not legends{align(center,x.body)}
      if kind!=table{
        if art-only{if x.n!=none{block(width:100%,[#x.supplement #x.n])}}
        else if cap!=none{block(width:100%,cap)}
      }
      if not art-only{
        if x.translated!=none{block(x.translated)}
        if x.note!=none{block(x.note)}
        x.footnotes
      }
    }
  }
  let body-with-statements()={
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let method=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","methodology","materials and methods","material and methods"))
    let method-end=if method!=none{let next=nodes.slice(method+1).position(e=>e.func()==heading and e.depth==1);if next==none{nodes.len()}else{method+1+next}}else{none}
    let ethical()={if has(safe("ethics-statement")){heading(level:2,numbering:none)[Ethical considerations];safe("ethics-statement")};if has(safe("consent")){heading(level:2,numbering:none)[Consent];safe("consent")}}
    let limit=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("limitations and recommendations","limitations","recommendations"))
    let limit-end=if limit!=none{let next=nodes.slice(limit+1).position(e=>e.func()==heading and e.depth==1);if next==none{nodes.len()}else{limit+1+next}}else{none}
    for (i,e) in nodes.enumerate(){
      if method-end!=none and i==method-end{ethical()}
      if limit-end!=none and i==limit-end and has(s("limitations-recommendations")){s("limitations-recommendations")}
      e
    }
    if method-end==nodes.len(){ethical()}
    if method==none and (has(safe("ethics-statement")) or has(safe("consent"))){heading(numbering:none)[Methods];ethical()}
    if has(s("limitations-recommendations")){if limit==none{heading(numbering:none)[Limitations and recommendations];s("limitations-recommendations")}else if limit-end==nodes.len(){s("limitations-recommendations")}}
    s("figures");s("tables")
    render-appendix()
  }
  let title-sheet()={
    author-front()
    if not blind{
      sec("acknowledgements",[Acknowledgements])
      if m("coi_location",default:"title")=="title"{sec("competing-interests",[Declaration of competing interest])}
      field("Word count:",m("word_count"))
    }
  }
  let abstract-part()={
    let keys=(("abstract-background","Background"),("abstract-aim","Aim"),("abstract-methods","Methods"),("abstract-results","Results"),("abstract-conclusion","Conclusion"))
    if has(s("abstract")) or keys.any(q=>has(s(q.first()))){
      heading(numbering:none)[Abstract]
      if has(s("abstract")){s("abstract")}
      for (k,label) in keys{field(label+":",s(k))}
    }
    if has(safe("trial-registration")){block(width:100%,sticky:true,[*Registration identifier:* #safe("trial-registration")])}
    let kw=m("keywords_list",default:())
    if kw.len()>0{field("Keywords:",kw.join("; "))}
  }
  let cover()=if not blind{title();sec("cover-letter",[Cover letter])}else{title()}
  if mode=="title-page"{title-sheet();return}
  if mode=="cover-letter"{cover();return}
  if mode=="declaration"{title();if not blind{sec("competing-interests",[Declaration of competing interest])};return}
  if mode=="highlights"{sec("highlights",[Highlights]);return}
  
  if mode=="supplement"{title();sec("supplementary",[Supplementary material]);return}
  if mode in ("figures","tables","captions"){
    set footnote.entry(separator:none)
    collect(body-with-statements(),only:true)
    if mode=="tables"{heading(numbering:none)[Tables];replay(table)}
    else if mode=="captions"{heading(numbering:none)[Figure legends];replay(image,legends:true);s("figure-legends")}
    else{heading(numbering:none)[Figures];replay(image,art-only:true)}
    return
  }
  if not blind{title-sheet();if has(s("body")) or has(s("abstract")) or has(s("abstract-methods")) or has(s("abstract-results")){pagebreak(weak:true);title()}}
  else{title()}
  abstract-part()
  collect(body-with-statements())
  safe-sec("funding",[Funding])
  safe-sec("author-contributions",[CRediT authorship contribution statement])
  
  safe-sec("data-availability",[Data availability])
  safe-sec("ai-declaration",[Declaration of generative AI and AI-assisted technologies in the writing process])
  
  refs-list()
  context if query(<neutral-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){heading(numbering:none)[Figure legends];replay(image,legends:true);s("figure-legends")}
  if mode=="complete"{
    context if query(<neutral-art>).any(m=>m.value.kind==image){pagebreak(weak:true);heading(numbering:none)[Figures];replay(image,art-only:true)}
    if has(s("highlights")){pagebreak(weak:true);sec("highlights",[Highlights])}
    
    if has(s("supplementary")){pagebreak(weak:true);sec("supplementary",[Supplementary material])}
    if not blind and has(s("cover-letter")){pagebreak(weak:true);cover()}
    if not blind and has(s("competing-interests")) and m("coi_location",default:"title")=="separate"{pagebreak(weak:true);sec("competing-interests",[Declaration of competing interest])}
  }else{
    if has(s("highlights")){block([Highlights are supplied separately.])}
    
    if has(s("supplementary")){block([Supplementary material is supplied separately.])}
    if not blind and has(s("cover-letter")){block([The cover letter is supplied separately.])}
  }
}

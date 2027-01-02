#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let named=not meta.is_blind
  let a=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let has(x)=x not in (none,"",[],[ ],())
  let s(k)=slots.at(if meta.is_blind and k in ("competing-interests","data-availability","funding","author-contributions","ethics","consent","consent-participate","consent-publish","ai-declaration","materials-availability","code-availability"){k+"-blind"}else{k},default:none)
  let lead=4pt
  let article-type=g("article_type",d:"research")
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1")
  set text(font:latin-serif,size:10pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:11pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3)):set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic",weight:"bold")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):set heading(numbering:none)
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):h=>[#strong(h.body). ]
  set math.equation(numbering:"(1)")
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  set figure.caption(separator:[ ])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:left+top,inset:4pt,stroke:(x:none,y:.5pt))
  show figure.caption:set text(size:9pt)
  show table:set text(size:9pt)
  show table.cell:set par(leading:lead,spacing:lead)
  show footnote.entry:set text(size:10pt)
  let body-table(body)=context{
    let start=here()
    counter("earth-basic-note").update(0)
    {
      show footnote:f=>{
        counter("earth-basic-note").step()
        context{
          let mark=numbering("a",counter("earth-basic-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<earth-basic-note>]
        }
      }
      body
    }
    context{
      let notes=query(selector(<earth-basic-note>).after(start).before(here()))
      for m in notes{block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
      if notes.len()>0{counter(footnote).update(n=>n - notes.len())}
    }
  }
  show footnote.entry:f=>context{if not query(<earth-basic-note>).any(m=>m.value.loc==f.note.location()){f}}
  show:oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,[#strong(p.number) #p.title]);if p.translated!=none{block(p.translated)}}else{p.captions}}
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{body-table(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let sec(k,title,required:false)=if has(s(k)) or required{heading(numbering:none,outlined:false,title);s(k)}
  let declarations()={
    heading(numbering:none,outlined:false)[Statements and Declarations]
    for (k,title,required) in (("funding",[Funding],false),("competing-interests",[Competing Interests],true),("author-contributions",[Author Contributions],false),("data-availability",[Data Availability],false),("materials-availability",[Materials Availability],false),("code-availability",[Code Availability],false),("ethics",[Ethics approval],false),("consent",[Consent],false),("consent-participate",[Consent to participate],false),("consent-publish",[Consent to publish],false)){
      if has(s(k)) or required{heading(level:2,numbering:none,outlined:false,title);s(k)}
    }
  }
  let title-page()={
    if has(meta.title){block(width:100%,below:14pt,align(center,text(size:16pt,weight:"bold",meta.title)))}
    if named{
      let units(x)=x.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
      let orgs=a.map(units).flatten().dedup()
      if a.len()>0{
        block(width:100%,a.map(x=>[#x.name#if units(x).len()>0{super(units(x).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}#if x.at("corresponding",default:false){super("*")}#if has(x.at("note",default:"")){footnote(numbering:_=>"")[#x.note]}#if has(x.at("present_address",default:"")){footnote(numbering:_=>"")[#x.present_address]}]).join(", "))
        for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
        let selected=a.filter(x=>x.at("corresponding",default:false))
        let emails=a.filter(x=>has(x.at("email",default:"")))
        if selected.len()==0 and emails.len()>0{selected=(emails.first(),)}
        for x in selected{if has(x.at("email",default:"")){block(width:100%,[*Corresponding author:* #x.name, #x.email])}}
        for x in a{
          if has(x.at("orcid",default:"")){block(width:100%,[#x.name, ORCID: #x.orcid])}
          let address=("department","location","address").map(k=>x.at(k,default:"")).filter(has).dedup()
          if address.len()>0{block(width:100%,[#x.name: #address.join(", ")])}
        }
      }
      s("contact-details")
      if mode!="supplement"{sec("acknowledgements",[Acknowledgments])}
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:lead,entry-spacing:lead)}
    else{s("bib_manual")}
  }
  let collect(body,source-only:false,inline:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes}))<earth-art>])
      if not source-only{if inline{f}else{block(width:100%,above:6pt,below:6pt,[#f.supplement#if n!=none{[ #n]} #if f.kind==table{[appears at the end of the manuscript.]}else{[is supplied separately.]}])}}
    }
    if source-only or not inline{
      show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,note:none,translated:none,footnotes:none))<earth-art>])
      if source-only{
        show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<earth-hidden-note>])}
        pdf.artifact(body)
      }else{body}
    }else{body}
  }
  let art(kind,images:false,each:false)=context{
    let items=query(<earth-art>).map(m=>m.value).filter(x=>x.kind==kind)
    if not images and items.len()>0{heading(outlined:false,numbering:none,if kind==table{[Table captions]}else{[Figure legends]})}
    for (i,x) in items.enumerate(){
      if each and i>0{pagebreak(weak:true)}
      if kind==table and x.title!=none{block(width:100%,below:6pt,[#strong[Table#if x.n!=none{[ #x.n]}] #x.title])}
      if images{if kind==table{body-table(x.body)}else{align(center,x.body)}}
      if kind==image and not images and x.title!=none{block(width:100%,above:6pt,[#strong[Fig.#if x.n!=none{[ #x.n]}] #x.title])}
      if not images or kind==table{
        if x.translated!=none{block(x.translated)}
        if x.note!=none{block(x.note)}
        if x.footnotes!=none{x.footnotes}
      }
    }
  }
  let appendices()=if has(s("appendix")){
    let ap=s("appendix")
    let nodes=ap.at("children",default:(ap,))
    let cuts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      counter(heading).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if cuts.len()==0{heading(level:1)[Appendix]}
        oni-run-in-headings(nodes.slice(if i==0{0}else{cuts.at(i)},cuts.at(i+1,default:nodes.len())).join(),levels:(4,5,6))
      }
    }
  }
  if mode=="title"{title-page();return}
  if mode=="declarations"{title-page();declarations();return}
  if mode=="cover"{
    if named{heading(numbering:none)[Cover letter];title-page();s("cover-letter");sec("reviewer-suggestions",[Suggested international reviewers])}
    return
  }
  if mode=="supplement"{
    block([Arabian Journal for Science and Engineering])
    title-page()
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    sec("supplement",[Supplementary Information])
    sec("supplementary-caption",[Supplementary captions])
    refs()
    return
  }
  let abstract-block()={
    sec("abstract",[Abstract])
    for (k,title) in (("abstract-purpose",[Purpose]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusion",[Conclusion])){if has(s(k)){block(width:100%,above:3pt,[#strong(title) #s(k)])}}
  }
  let body=s("body")
  let nodes=if has(body){body.at("children",default:(body,))}else{()}
  let method=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","methodology"))
  let with-ai={
    if method!=none and has(s("ai-declaration")){
      let next=nodes.slice(method+1).position(e=>e.func()==heading and e.depth==1)
      let stop=if next==none{nodes.len()}else{method+1+next}
      nodes.slice(0,stop).join()
      sec("ai-declaration",[AI use declaration])
      nodes.slice(stop).join()
    }else{body;sec("ai-declaration",[AI use declaration])}
  }
  let main-content()={
    oni-run-in-headings(with-ai,levels:(4,5,6))
    s("tables")
    s("figures")
    appendices()
  }
  if mode in ("figures","tables","captions"){
    set footnote.entry(separator:none)
    show footnote.entry:f=>context if not query(<earth-hidden-note>).any(m=>m.value==f.note.location()){f}
    collect(main-content(),source-only:true)
    if mode=="captions"{art(image)}
    else{art(if mode=="tables"{table}else{image},images:true,each:true)}
    return
  }
  title-page()
  block(text(style:"italic",(research:"Research Article","technical-note":"Technical Note","technical-report":"Technical Report","invited-review":"Invited Review").at(article-type,default:"Research Article")))
  abstract-block()
  if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join("; ")])}
  counter(footnote).update(0)
  if mode=="main"{collect(main-content(),inline:false)}else{main-content()}
  declarations()
  refs()
  if mode=="main"{
    art(image)
    art(table,images:true)
  }
  if mode=="complete"{
    sec("supplement",[Supplementary Information])
    sec("supplementary-caption",[Supplementary captions])
    if named{sec("cover-letter",[Cover letter]);sec("reviewer-suggestions",[Suggested international reviewers])}
  }else{
    if has(s("supplement")) or has(s("supplementary-caption")){[Supplementary information is supplied separately.];parbreak()}
    if named and (has(s("cover-letter")) or has(s("reviewer-suggestions"))){block([Cover letter and suggested reviewers accompany the submission separately.])}
  }
}

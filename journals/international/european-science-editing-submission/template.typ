#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if meta.is_blind and k in ("data-availability","competing-interests","funding","author-contributions","ethics-statement","consent","ai-declaration","ai-methods","ai-prompts","response-to-reviewers") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  let selected=a.filter(x=>x.at("corresponding",default:false)).slice(0,calc.min(1,a.filter(x=>x.at("corresponding",default:false)).len()))
  let fallback=a.find(x=>has(x.at("email",default:"")))
  let corresponding(x)=x in selected or (selected.len()==0 and x==fallback)
  set document(title: if has(meta.title) { meta.title } else { "Manuscript" }, author: a.map(x => x.name))
  let unit-name(u)=if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(unit-name(u)))
  let orgs = a.map(units).flatten().dedup(key:u=>unit-name(u))
  let author-notes=a.filter(x=>has(x.at("note",default:"")) or has(x.at("present_address",default:"")))
  let marks(x)=units(x).map(u=>numbering("a",orgs.position(v=>unit-name(v)==unit-name(u))+1)).join(",")
  let sec(k, label) = {
    if has(s(k)) {
      heading(numbering:none,outlined:false,level:1,label)
      s(k)
    }
  }
  let bib(label, size, lead) = {
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none,outlined:false,level:1,label)
      if has(s("bibliography")){render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:12pt)}
      else{s("bib_manual")}
    }
  }
  let part=g("document_part",d:"main")
  let contact()=if not meta.is_blind{
    if has(s("contact-details")){s("contact-details");parbreak()}
    for x in a{
      let address=x.at("address",default:"")
      if has(address) and not units(x).any(u=>address in (u.name,u.at("name_en",default:""))){block(width:100%,[#x.name: #address])}
      if has(x.at("email",default:"")) or corresponding(x){
        block(width:100%,[#if corresponding(x){[Corresponding author: ]}#x.name#if has(x.at("email",default:"")){[, #x.email]}])
      }
      if has(x.at("orcid",default:"")){block(width:100%,text(size:11pt,[#x.name: #x.orcid]))}
    }
  }
  let author-front()={
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:16pt,meta.title))}
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if corresponding(x){super("*")}#if x in author-notes{footnote([#x.at("note",default:"")#if has(x.at("present_address",default:"")){[ Present address: #x.present_address]}])}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:11pt,[#super(numbering("a",i+1)) #unit-name(u)]))}
    }
    contact()
    if not meta.is_blind and has(s("group-authorship")){block(width:100%,[On behalf of #s("group-authorship")])}
  }
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:3.6pt,spacing:8pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,weight:"bold",style:"italic")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:10pt,weight:"regular")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.caption: set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption: set text(size:9pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:9pt)
  show table.cell: set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  show footnote.entry: set text(size:8pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:2pt)
  set table(stroke:(x:none,y:.45pt),inset:(x:4pt,y:4pt))
  let source-art(content,appendix:false) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((appendix:appendix,kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
      }
    }
    show table:t=>pdf.artifact([#metadata((appendix:appendix,kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])
    show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
    show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
    pdf.artifact(content)
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=str(counter("export-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body)
      if not p.above{v(6pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  let art-dest(k,n)=label("ese-art-"+(if k==table{"table"}else{"figure"})+"-"+str(n))
  show ref:r=>context{
    let f=r.element
    if part in ("main","preview") and f!=none and f.func()==figure and query(<export-art>).any(m=>m.value.at("origin",default:none)==f.location()){
      let record=query(<export-art>).find(m=>m.value.at("origin",default:none)==f.location()).value
      if record.n!=none{
        let sup=if r.supplement==auto{f.supplement}else{r.supplement}
        link(art-dest(f.kind,record.n),[#if sup!=none{[#sup ]}#record.n])
      }else{r}
    }else{r}
  }
  let separate-art(kind, legends:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind and not x.at("appendix",default:false))
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      if not legends and part in ("main","preview") and x.n!=none{[#metadata(none)#art-dest(kind,x.n)]}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none{block(width:100%,above:6pt,caption)}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if not legends{x.footnotes}
    }
  }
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
            show heading.where(level:1): h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
            show figure.where(kind:table): set figure(numbering:n=>numbering("A.1",i+1,n))
            show figure.where(kind:image): set figure(numbering:n=>numbering("A.1",i+1,n))
            set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(start,stop).join()
          }
        }
      }
  }
  let all-art()={source-art(s("body"));source-art(s("tables"));source-art(s("figures"));source-art(render-appendix())}
  let cover()=if not meta.is_blind {author-front();sec("cover-letter",[Cover letter]);sec("permissions",[Permissions])}
  let title-info()={author-front();if not meta.is_blind{sec("funding-source",[Funding source]);sec("author-note",[Author note])}}
  let capture(f)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
    pdf.artifact([#metadata((origin:f.location(),kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
  }
  let art-flow(b)={
    show figure.where(kind:image):capture
    show figure.where(kind:table):capture
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])
    b
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()) and not query(<ese-body-note>).any(m=>m.value==f.note.location()){f}}
  let note-flow(b)={
    show footnote:f=>context{
      pdf.artifact([#metadata(f.location())<ese-body-note>])
      if part=="preview"{[ [Author note: #f.body] ]}else{[ [Footnotes are not accepted by European Science Editing. Integrate this note into the manuscript before submission.] ]}
    }
    b
  }
  if part in ("figures","tables"){
    set page(numbering:none);set footnote.entry(separator:none)
    all-art();separate-art(if part=="tables"{table}else{image})
    return
  }
  let supporting()={
    author-front();sec("supplementary",[Supplementary material]);sec("ai-prompts",[AI use details and prompts])
  }
  if part=="cover-letter"{cover();return}
  if part=="title-page"{title-info();return}
  if part=="response"{author-front();sec("response-to-reviewers",[Response to reviewers]);return}
  if part=="supplement"{supporting();bib([References],12pt,4pt);return}
  title-info()
  let labels=(original:"Original Article",review:"Review",viewpoint:"Viewpoint",correspondence:"Correspondence")
  let kind=g("article_type",d:"original")
  block([Article type: #labels.at(kind,default:"Original Article")])
  let abs=(("abstract-background","Background"),("abstract-objectives","Objectives"),("abstract-methods","Methods"),("abstract-results","Results"),("abstract-conclusions","Conclusions"))
  if has(s("abstract")) or abs.any(x=>has(s(x.at(0)))){
    heading(numbering:none)[Abstract]
    s("abstract")
    for (k,t) in abs{if has(s(k)){block(width:100%,[#if kind=="original"{strong([#t:]);[ ]}#s(k)])}}
  }
  if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
  let doc=s("body")
  let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
  let method=nodes.position(x=>x.func()==heading and x.depth==1 and lower(number-text(x.body)) in ("methods","materials and methods","methodology","material and methods"))
  let methods-extra()=for (k,t) in (("ethics-statement","Ethical approval"),("consent","Informed consent"),("ai-methods","AI use in methods")){if has(s(k)){heading(level:2,numbering:none,t);s(k);parbreak()}}
  note-flow(art-flow({
    if method!=none{
      let next=nodes.slice(method+1).position(e=>e.func()==heading and e.depth==1)
      let stop=if next==none{nodes.len()}else{method+1+next}
      nodes.slice(0,stop).join();methods-extra();nodes.slice(stop).join()
    }else{nodes.join();if ("ethics-statement","consent","ai-methods").any(k=>has(s(k))){heading(numbering:none)[Methods];methods-extra()}}
    s("tables");s("figures")
  }))
  if has(s("notes")){if part=="preview"{sec("notes",[Author notes])}else{block([Text notes are not part of this journal’s submission; integrate them into the manuscript before submission.])}}
  sec("author-contributions",[Author contributions])
  if has(s("data-availability")) or (kind=="original" and not meta.is_blind and has(s("body"))){heading(numbering:none)[Data sharing statement];s("data-availability")}
  if not meta.is_blind and (has(s("acknowledgements")) or has(s("funding"))){heading(numbering:none)[Acknowledgments];s("acknowledgements");s("funding")}
  sec("ai-declaration",[AI declaration])
  if has(s("competing-interests")) or (not meta.is_blind and has(s("body"))){heading(numbering:none)[Competing interests];s("competing-interests")}
  bib([References],12pt,4pt)
  note-flow(art-flow(render-appendix()))
  context if query(<export-art>).any(m=>m.value.kind==table){pagebreak(weak:true);separate-art(table)}
  context if query(<export-art>).any(m=>m.value.kind==image){pagebreak(weak:true);separate-art(image)}
  sec("figure-legends",[Figure legends])
  if part=="preview"{
    if has(s("supplementary")) or has(s("ai-prompts")){pagebreak(weak:true);supporting()}
    if has(s("response-to-reviewers")){pagebreak(weak:true);sec("response-to-reviewers",[Response to reviewers])}
    if not meta.is_blind and (has(s("cover-letter")) or has(s("permissions"))){pagebreak(weak:true);cover()}
  }else{
    if has(s("supplementary")) or has(s("ai-prompts")){block([Supplementary files accompany the manuscript separately.])}
    if has(s("response-to-reviewers")){block([The response accompanies the revision separately.])}
    if not meta.is_blind and (has(s("cover-letter")) or has(s("permissions"))){block([The cover letter accompanies the submission separately.])}
  }
}

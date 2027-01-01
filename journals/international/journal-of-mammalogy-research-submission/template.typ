#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if meta.is_blind and k in ("funding","competing-interests","data-availability","ai-research","ai-declaration","author-contributions") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let revision=g("submission_stage",d:"initial")=="revision"
  let a = if meta.is_blind { () } else { meta.authors }
  let corresponding=a.find(x=>x.at("corresponding",default:false))
  if corresponding==none{corresponding=a.find(x=>has(x.at("email",default:"")))}
  set document(title: meta.title, author: a.map(x => x.name))
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let author-notes=a.filter(x=>has(x.at("note",default:"")) or has(x.at("present_address",default:"")))
  let marks(x)=units(x).map(u=>numbering("1",orgs.position(v=>v.name==u.name)+1)).join(",")
  let sec(k, label) = {
    if has(s(k)) {
      heading(numbering:none,outlined:false,level:1,label)
      s(k)
    }
  }
  let bib(label, size, lead) = {
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none,outlined:false,level:1,label)
      if has(s("bibliography")){render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:0pt,hanging-indent:.5in)}
      else{s("bib_manual")}
    }
  }
  let contact()=if not meta.is_blind{
    if has(s("contact-details")){s("contact-details");parbreak()}
    for x in a{
      let address=x.at("address",default:"")
      if has(address) and not units(x).any(u=>address in (u.name,u.at("name_en",default:""))){block(width:100%,[#x.name: #address])}
      if has(x.at("email",default:"")) or x.at("corresponding",default:false){
        block(width:100%,[#if x==corresponding{[Corresponding author: ]}#x.name#if has(x.at("email",default:"")){[, #x.email]}])
      }
      if has(x.at("orcid",default:"")){block(width:100%,text(size:12pt,[#x.name: #x.orcid]))}
    }
  }
  let author-front()={
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:12pt,meta.title))}
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x==corresponding{super("*")}#if x in author-notes{footnote([#x.at("note",default:"")#if has(x.at("present_address",default:"")){[ Present address: #x.present_address]}])}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:12pt,style:if revision{"italic"}else{"normal"},[#super(numbering("1",i+1)) #u.name]))}
    }
    contact()
  }
  set page(paper:"a4",margin:2.5cm,numbering:"1",number-align:center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:.85em,bottom-edge:-.15em,hyphenate:false)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading.where(level:1):set align(left)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:15.6pt,below:0pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,weight:"bold",style:"italic")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:12pt,weight:"regular",style:"normal")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption: set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  show figure.caption: set text(size:12pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:12pt)
  show table.cell: set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  show footnote.entry: set text(size:12pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:15.6pt)
  set table(inset:(x:4pt,y:4pt))
  let source-art(content) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
      }
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])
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
          let n=counter("export-table-note").get().first()
          let mark=numbering("a",n)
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
  let alt-plain(c)=if c==none {""} else if c.has("text") {c.text} else if c.func() in ([ ].func(),linebreak,parbreak) {" "} else if c.has("children") {c.children.map(alt-plain).join("")} else if c.has("body") {alt-plain(c.body)} else {""}
  let image-alt-values(c)=if c==none {()} else if c.func()==image {(c.at("alt",default:none),)} else {c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and a!=alt-plain(title)).dedup()
  let alt-line(body,title)=block(width:100%,above:4pt,align(left,[*Alt text:* #let values=meaningful-alt(body,title); #if values.len()==0 {[Please add a description of this figure for readers who cannot see it.]} else {values.join("; ")}]))
  let appendix-alt = state("appendix-alt",false)
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body)
      if not p.above{v(6pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{context if appendix-alt.get(){
      if p.above{p.captions;alt-line(p.body,p.title);p.body}else{p.body;p.captions;alt-line(p.body,p.title)}
      if p.note!=none{block(above:4pt,p.note)}
      p.footnotes
    }else{oni-figure-layout(p)}}
  })
  let separate-art(kind, legends:false, artwork:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none and not artwork{block(width:100%,above:6pt,caption);alt-line(x.body,x.title)}
      if artwork and x.n!=none{block(width:100%,above:6pt,[#x.supplement #x.n])}
      if not artwork and not (legends and kind==table) and x.translated!=none{block(x.translated)}
      if not artwork and not (legends and kind==table) and x.note!=none{block(x.note)}
      if not artwork and not (legends and kind==table){x.footnotes}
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
            show heading.where(level:1): h=>block(width:100%,above:15.6pt,below:0pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
            show figure.where(kind:table): set figure(numbering:n=>numbering("A.1",i+1,n))
            show figure.where(kind:image): set figure(numbering:n=>numbering("A.1",i+1,n))
            set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(start,stop).join()
          }
        }
      }
  }
  let part=g("document_part",d:"main")
  let collect-image=part in ("main","complete")
  let collect-table=part in ("main","complete")
  let leading=15.6pt
  let lines-on=part in ("main","complete") and g("line_numbers",d:true)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:6pt) if lines-on
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  let title-page()={set par(first-line-indent:0pt,justify:false);author-front()}
  let abstract()={
    if has(s("abstract")){heading(numbering:none,[Abstract]);s("abstract")}
  }
    let front-abstract()={
    if has(s("teaser-text")){heading(numbering:none,[Teaser Text]);s("teaser-text")}
    abstract()
    if meta.keywords_list.len()>0{block([*Key words:* #meta.keywords_list.sorted().join(", ")])}
  }
  if part=="title-page"{title-page();front-abstract();return}
  if part=="teaser-image"{show figure:it=>it.body;s("teaser-image");return}
  if part=="cover-letter"{if not meta.is_blind{title-page();sec("cover-letter",[Cover letter]);sec("cover-related-work",[Related manuscripts]);sec("cover-ai",[Disclosure of AI use])};return}
  if part=="response"{if not meta.is_blind{sec("reviewer-response",[Response to reviewers])};return}
  if part=="supplement"{set figure(numbering:"S1");set math.equation(numbering:"(S1)");sec("supplementary",[Supplementary material]);bib([References],12pt,leading);return}
  if part in ("figures","captions","tables"){
    for content in (s("body"),s("tables"),s("figures"),render-appendix()){source-art(content)}
    if part=="captions"{sec("figure-legends",[Figure captions])}
    separate-art(if part=="tables"{table}else{image},legends:part=="captions",artwork:part=="figures")
    return
  }
  {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context{
      if (f.kind==table and collect-table) or (f.kind==image and collect-image){
        let p=oni-parts(f)
        let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:[])}else{p}
        let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:v.body,title:v.title,note:v.note,translated:v.translated,footnotes:v.footnotes))<export-art>])
        block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==table{[appears after the references.]}else if revision and part!="complete"{[is supplied separately; see figure legends.]}else{[appears after the references.]}])
      }else{f}
    }
    show table:t=>if collect-table{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>]);[Unnumbered table appears after the references.]}else{t}
    title-page();front-abstract()
    if revision{pagebreak(weak:true)}
    let doc=s("body");let bits=if has(doc){doc.at("children",default:(doc,))}else{()}
    let method=bits.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","method","materials and methods","methodology"))
    let methods-last()=if has(s("ai-research")){heading(level:2,numbering:none,[Use of AI in research]);s("ai-research")}
    {
    show heading.where(level:1):h=>if revision and lower(number-text(h.body))=="introduction"{[]}else{h}
    if method!=none{let next=bits.slice(method+1).position(e=>e.func()==heading and e.depth==1);let stop=if next==none{bits.len()}else{method+1+next};bits.slice(0,stop).join();methods-last();bits.slice(stop).join()}
    else{bits.join();if has(s("ai-research")){heading(numbering:none,[Method]);methods-last()}}
    }
    s("tables");s("figures")
    if (not meta.is_blind and has(s("acknowledgements"))) or has(s("ai-declaration")){
      heading(numbering:none,[Acknowledgements])
      if not meta.is_blind{s("acknowledgements")}
      if has(s("ai-declaration")){parbreak();s("ai-declaration")}
    }
    if has(s("supplementary-note")) or has(s("supplementary")){heading(numbering:none,[Supplementary Data]);s("supplementary-note");if has(s("supplementary")) and part!="complete"{parbreak();[Supplementary data are supplied separately.]}}
    sec("author-contributions",[Author Contributions])
    sec("funding",[Funding])
    if has(s("competing-interests")) or (not meta.is_blind and g("no_competing_interests",d:false)){
      heading(numbering:none,[Conflict of Interest]);if has(s("competing-interests")){s("competing-interests")}else{[None declared.]}
    }
    sec("data-availability",[Data availability])
  }
  bib([References],12pt,leading)
  if revision{
    context if query(<export-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none,[Figure Legends]);s("figure-legends");separate-art(image,legends:true)}
  }
  context if query(<export-art>).any(m=>m.value.kind==table){pagebreak(weak:true);separate-art(table)}
  if not revision or part=="complete"{
    context if query(<export-art>).any(m=>m.value.kind==image){pagebreak(weak:true);separate-art(image,artwork:revision)}
  }
  if not revision{sec("figure-legends",[Figure Legends])}
  if has(s("appendix")){pagebreak(weak:true);appendix-alt.update(true);render-appendix();appendix-alt.update(false)}
  if has(s("teaser-image")) and part!="complete"{block([Teaser image is supplied separately.])}
  if part=="complete"{
    if has(s("teaser-image")){pagebreak(weak:true);heading(numbering:none,[Teaser image]);s("teaser-image")}
    if has(s("supplementary")){pagebreak(weak:true);counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);set figure(numbering:"S1");set math.equation(numbering:"(S1)");sec("supplementary",[Supplementary material])}
    if not meta.is_blind{sec("cover-letter",[Cover letter]);sec("cover-related-work",[Related manuscripts]);sec("cover-ai",[Disclosure of AI use]);sec("reviewer-response",[Response to reviewers])}
  }else{
    if not meta.is_blind and (has(s("cover-letter")) or has(s("cover-related-work")) or has(s("cover-ai"))){block([Cover letter is supplied separately.])}
    if not meta.is_blind and has(s("reviewer-response")){block([Response to reviewers is supplied separately.])}
  }
}

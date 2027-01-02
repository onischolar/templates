#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],(),[ ])
  let safe=("acknowledgements","funding","ethics","consent","conflicts","author-contributions","data-availability","ai-declaration")
  let s(k)=slots.at(if meta.is_blind and k in safe{k+"-blind"}else{k},default:[])
  let part=g("document_part",d:"complete")
  let a=if meta.is_blind{()}else{meta.authors}
  let units(x)=x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs=a.map(units).flatten().dedup(key:u=>u.name)
  let marks(x)=units(x).map(u=>numbering("a",orgs.position(v=>v.name==u.name)+1)).join(",")
  let correspondents=a.filter(x=>x.at("corresponding",default:false))
  let fallback=if correspondents.len()==0{a.find(x=>has(x.at("email",default:"")))}
  let is-corresponding(x)=x in correspondents or (fallback!=none and x==fallback)
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:center)
  set text(font:latin-serif,size:10pt,lang:meta.lang_code,top-edge:10pt,bottom-edge:0pt,hyphenate:false)
  set par(leading:3.8pt,spacing:6pt,first-line-indent:0pt,justify:false)
  set heading(numbering:"1.1.1")
  show heading:set par(first-line-indent:0pt)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(sticky:true,above:12pt,below:6pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:6pt)
  set figure.caption(separator:[ ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.caption:set text(size:10pt)
  show table:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set table(inset:(x:4pt,y:4pt),align:left+top,fill:none)
  show footnote.entry:set text(size:10pt)
  let title()=block(width:100%,sticky:true,below:8pt,text(size:14pt,weight:"bold",meta.title))
  let sec(k,t)=if has(s(k)){heading(level:1,numbering:none,outlined:false,t);s(k);parbreak()}
  let bib()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(level:1,numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:3.8pt,entry-spacing:6pt,hanging-indent:10pt)}else{s("bib_manual")}
  }
  let authors()=if a.len()>0{
    block(width:100%,below:6pt,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if is-corresponding(x){super("*")}]).join(", "))
    for (i,u) in orgs.enumerate(){block(width:100%,[#super(numbering("a",i+1)) #u.name])}
    for x in a{
      let address=x.at("address",default:"")
      if has(address) and not units(x).any(v=>address in (v.name,v.at("name_en",default:""))){block(width:100%,[#x.name: #address])}
      if has(x.at("email",default:"")) or is-corresponding(x){block(width:100%,[#if is-corresponding(x){[Corresponding author: ]}#x.name#if has(x.at("email",default:"")){[, #x.email]}])}
      if has(x.at("orcid",default:"")){block(width:100%,[#x.name — ORCID: #x.orcid])}
      if has(x.at("present_address",default:"")){block(width:100%,[#x.name — Present address: #x.present_address])}
      if has(x.at("note",default:"")){block(width:100%,[#x.name: #x.note])}
    }
    if has(g("correspondence_address")){block([Correspondence address: #g("correspondence_address")])}
  }
  let title-page()={
    title()
    authors()
    if not meta.is_blind{sec("acknowledgements",[Acknowledgments]);sec("funding",[Funding])}
  }
  let capture-figure(f)=context {
    let p=oni-parts(f)
    if p==none{p=(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}
    if p!=none {
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
    }
  }
  let source-art(content) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): capture-figure
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])
    show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
    show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
    pdf.artifact(content)
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()) and not query(<jbsme-note>).any(m=>m.value.loc==f.note.location()){f}}
  let table-body(body,after:[])=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=numbering("a",counter("export-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    after
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  let separate-art(kind, legends:false, main-captions:false)=context {
    set footnote.entry(separator:none)
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)
    if main-captions and (items.len()>0 or has(s("figure-legends"))){heading(numbering:none)[Figure captions]}
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#strong([#x.supplement #x.n]) #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      if not legends {
        if kind==table {
          if caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
          table-body(x.body)
        }else{align(center,x.body)}
      }
      if kind!=table and caption!=none{block(width:100%,above:6pt,caption)}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      x.footnotes
    }
    if main-captions{s("figure-legends")}
  }
  let caption(p)=if p.title!=none{
    block(width:100%,sticky:p.above,above:if p.above{0pt}else{5pt},below:if p.above{5pt}else{0pt},align(left,[#if p.number!=none{strong(p.number);[ ]}#p.title]))
    if p.translated!=none{block(width:100%,align(left,p.translated))}
  }
  let render-art(p)={
    if p.above{p.words;caption(p);p.body}else{p.body;caption(p)}
    if p.note!=none{block(width:100%,above:4pt,align(left,p.note))}
  }
  let art-layout(p)=context {
    if p.kind!=table{render-art(p);p.footnotes;return}
    let start=here()
    counter("jbsme-note").update(0)
    {
      show footnote:f=>{
        counter("jbsme-note").step()
        context {
          let mark=numbering("a",counter("jbsme-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<jbsme-note>]
        }
      }
      render-art(p)
    }
    context for n in query(selector(<jbsme-note>).after(start).before(here())){
      block(width:100%,above:3pt,align(left,[#super(n.value.mark) #n.value.body]))
    }
  }
  set footnote.entry(separator:none)
  show: oni-figures.with(layout:art-layout)
  let appendix()=if has(s("appendix")){
    let doc=s("appendix")
    let nodes=doc.at("children",default:(doc,))
    let cuts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).at("depth",default:1)==1)
    counter(heading).update(0)
    set heading(numbering:(..n)=>if n.pos().len()==1{[Appendix #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())})
    if cuts.len()==0{heading(numbering:none)[Appendix A]}
    doc
  }
  let supplementary()=if has(s("supplement")){
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    sec("supplement",[Supplementary Material])
  }
  let ai()=sec("ai-declaration",[Use of generative AI in research])
  let body()={
    let ordered=(("introduction",[Introduction]),("methods",[Methods]),("results",[Results]),("discussion",[Discussion]),("conclusions",[Conclusions]))
    let match-head(h)=if h!=none{
      let name=lower(number-text(h.body))
      let aliases=(background:"introduction",method:"methods","materials and methods":"methods","material and methods":"methods",methodology:"methods",experimental:"methods","experimental section":"methods","results and discussion":"results",conclusion:"conclusions")
      aliases.at(name,default:name)
    }else{""}
    let doc=s("body")
    let groups=()
    let group=(head:none,items:())
    for node in if has(doc){doc.at("children",default:(doc,))}else{()}{
      if node.func()==heading and node.depth==1{
        if group.head!=none or group.items.len()>0{groups.push(group)}
        group=(head:node,items:())
      }else{group.items.push(node)}
    }
    if group.head!=none or group.items.len()>0{groups.push(group)}
    let represented=groups.map(g=>match-head(g.head))
    let standalone(k,label)=if has(s(k)){heading(label);s(k);parbreak();if k=="methods"{ai()}}
    for (k,label) in ordered.slice(0,2){if k not in represented{standalone(k,label)}}
    let emitted=()
    for g in groups{
      let k=match-head(g.head)
      if g.head!=none{g.head}
      if k in ordered.map(v=>v.first()) and k not in emitted and has(s(k)){s(k);parbreak()}
      g.items.join()
      if k=="methods" and k not in emitted{ai()}
      emitted.push(k)
    }
    for (k,label) in ordered.slice(2){if k not in represented{standalone(k,label)}}
    if "methods" not in represented and not has(s("methods")){ai()}
    sec("abbreviations",[Abbreviations])
    s("tables");s("figures")
  }
  let declarations()={
    heading(numbering:none)[Statements and Declarations]
    heading(level:2,numbering:none)[Competing Interests]
    if has(s("conflicts")){s("conflicts")}else if g("no_competing_interests",d:false){[The authors declare no competing interests.]}
    for (k,label) in (("ethics",[Ethics approval]),("consent",[Consent]),("author-contributions",[Author contributions]),("data-availability",[Data availability])){
      if has(s(k)){heading(level:2,numbering:none,label);s(k)}
    }
  }
  if part=="title-page"{title-page();return}
  if part=="supplement"{block([Journal of the Brazilian Society of Mechanical Sciences and Engineering]);title();authors();supplementary();bib();return}
  if part=="cover"{title();if not meta.is_blind{authors();sec("cover-letter",[Cover letter])};return}
  if part in ("figures","captions","tables"){
    set page(numbering:none)
    source-art(s("body"));source-art(s("figures"));source-art(s("tables"));source-art(appendix())
    separate-art(if part=="tables"{table}else{image},legends:part=="captions")
    if part=="captions"{sec("figure-legends",[Additional figure captions])}
    return
  }
  title-page()
  sec("abstract",[Abstract])
  if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
  body()
  declarations()
  bib()
  appendix()
  sec("figure-legends",[Additional figure captions])
  if has(s("supplement")){
    if part=="complete"{pagebreak(weak:true);block([Journal of the Brazilian Society of Mechanical Sciences and Engineering]);title();authors();supplementary()}
    else{block([Supplementary material is supplied separately.])}
  }
  if not meta.is_blind and has(s("cover-letter")){
    if part=="complete"{pagebreak(weak:true);sec("cover-letter",[Cover letter])}
    else{block([The cover letter is supplied separately.])}
  }
}

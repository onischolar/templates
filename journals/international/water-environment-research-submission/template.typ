#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_part",d:"main")
  let safe(k)=if named{s(k)}else{s(k+"-blind")}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let aff=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:.5in,all:true),justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set block(above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):it=>[#strong(it.body). #h(0.3em)]
  show heading.where(level:4):it=>[#strong(emph(it.body)). #h(0.3em)]
  show heading.where(level:5):it=>[#emph(it.body). #h(0.3em)]
  set math.equation(numbering:"(1)")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  set figure(gap:6pt)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure.caption:set align(left)
  show table:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set table(inset:4pt)
  show footnote.entry:e=>context if not query(<wer-table-note>).any(x=>x.value.loc==e.note.location()) and not query(<wer-source-note>).any(x=>x.value==e.note.location()){e}
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show raw.where(block:true):set block(above:12pt,below:12pt)
  let head(t,v)=if has(v){heading(numbering:none,t);v}
  let front()={
    set par(first-line-indent:0pt,justify:false)
    block(sticky:true,align(center,strong(meta.title)))
    if named and authors.len()>0{
      block(above:12pt,authors.map(a=>{
        let mark=units(a).map(u=>str(aff.position(x=>x==u)+1)).join(",")
        let tag=mark+(if a.at("corresponding",default:false){"*"}else{""})
        [#a.name#if tag!=""{super(tag)}]
      }).join(", "))
      for (i,u) in aff.enumerate(){block([#super(str(i+1)) #u])}
      for a in authors{
        let vals=(a.at("email",default:""),a.at("address",default:""),a.at("present_address",default:""),a.at("note",default:""),a.at("orcid",default:"")).filter(has)
        if vals.len()>0 or a.at("corresponding",default:false){
          block([#if a.at("corresponding",default:false){super("*")}#a.name: #vals.join("; ")])
        }
      }
      s("title-note");s("author-note");s("present-address")
    }
  }
  let declares(title-page:false)={
    if title-page and named and has(s("funding")){head([Funding statement],s("funding"))}
    heading(numbering:none)[Data availability statement]
    safe("data-availability")
    heading(numbering:none)[Conflict of interest]
    let co=safe("competing-interests")
    if has(co){co}else{safe("conflicts")}
    head([Ethics approval],safe("ethics"))
    head([Patient consent],safe("consent"))
    head([Clinical trial registration],safe("registration"))
    head([Permission to reproduce material],safe("permission"))
    head([AI declaration],safe("ai-declaration"))
    if named and (has(s("credit")) or has(s("author-contributions"))){head([Author contributions (CRediT)],[#s("credit") #s("author-contributions")])}
  }
  let support()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    heading(numbering:none)[Supporting information]
    s("supplementary")
  }
  let capture(doc,only:false,markers:true)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<wer-art>])
      if not only and markers{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==table{[follows in the tables section.]}else{[follows at the end of the manuscript.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<wer-art> #if not only and markers{[Unnumbered table follows in the tables section.]}])
    if only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<wer-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<wer-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("wer-note").update(0)
      {
        show footnote:f=>{counter("wer-note").step();context{let n=numbering("a",counter("wer-note").get().first());[#super(n)#metadata((loc:f.location(),table:i,mark:n,body:f.body))<wer-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<wer-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(item.value.mark) #item.value.body])}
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
  let graph()={
    set figure(numbering:none)
    show figure.where(kind:image):set figure(numbering:none,supplement:none)
    s("graphical-abstract")
  }
  if mode=="graphical-abstract"{
    set page(width:13cm,height:auto,margin:0pt,numbering:none)
    graph()
    return
  }
  if mode=="title"{
    front()
    declares(title-page:true)
    return
  }
  if mode=="cover"{
    heading(numbering:none)[Cover letter]
    if named{front();s("cover-letter")}
    return
  }
  if mode=="supplement"{
    front()
    support()
    return
  }
  front()
  if has(s("abstract")){
    heading(numbering:none)[Abstract]
    {set par(first-line-indent:0pt);s("abstract")}
  }
  if has(s("practitioner-points")){heading(numbering:none)[Practitioner Points];s("practitioner-points");parbreak()}
  if meta.keywords_list.len()>0{
    block(above:15.6pt,[#emph[Keywords:] #meta.keywords_list.join(", ")])
  }
  capture(oni-run-in-headings(s("body"),levels:(3,4,5)))
  capture({s("tables");s("figures")},markers:false)
  if named and (has(s("acknowledgements")) or has(s("funding"))){
    heading(numbering:none)[Acknowledgments]
    s("acknowledgements")
    if has(s("funding")){block([*Funding:* #s("funding")])}
  }
  declares()
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)}else{s("bib_manual")}
  }
  context if query(<wer-art>).any(x=>x.value.kind==table){
    pagebreak(weak:true)
    heading(numbering:none)[Tables]
    replay(table)
  }
  context if query(<wer-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){
    pagebreak(weak:true)
    heading(numbering:none)[Figure captions]
    replay(image);s("figure-legends")
  }
  context if query(<wer-art>).any(x=>x.value.kind==image){
    pagebreak(weak:true)
    replay(image,graphics:true,art-only:true)
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context{
      block(above:15.6pt,below:15.6pt,sticky:true,align(center,strong([Appendix #numbering("A",counter(heading).at(h.location()).first()). #h.body])))
    }
    let nodes=s("appendix").at("children",default:(s("appendix"),))
    let groups=()
    let current=()
    for n in nodes{
      if n.func()==heading and n.depth==1 and current.len()>0{groups.push(current);current=()}
      current.push(n)
    }
    if current.len()>0{groups.push(current)}
    let i=0
    for group in groups{
      if group.first().func()==heading and group.first().depth==1{i+=1}
      let letter=numbering("A",calc.max(i,1))
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        show figure.where(kind:image):set figure(numbering:n=>[#letter#n])
        show figure.where(kind:table):set figure(numbering:n=>[#letter#n])
        set math.equation(numbering:n=>[(#letter#n)])
        oni-run-in-headings(group.join(),levels:(3,4,5))
      }
    }
  }
  if mode=="complete"{
    if has(s("graphical-abstract")){pagebreak(weak:true);heading(numbering:none)[Graphical abstract];graph()}
    if has(s("supplementary")){pagebreak(weak:true);support()}
    if named and has(s("cover-letter")){pagebreak(weak:true);head([Cover letter],s("cover-letter"))}
  }else{
    if has(s("graphical-abstract")){block(emph[Graphical abstract is supplied separately.])}
    if has(s("supplementary")){block(emph[Supporting information is supplied separately.])}
    if named and has(s("cover-letter")){block(emph[Cover letter is supplied separately.])}
  }
}

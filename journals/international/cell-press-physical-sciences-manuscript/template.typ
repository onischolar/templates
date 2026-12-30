#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let names=authors.map(a=>a.name)
  let mode=g("document_part",d:"initial")
  let profile=g("journal_profile",d:"chem")
  let separate=mode=="final"
  let impact=if profile=="matter"{[Progress and potential]}else if profile=="one-earth"{[Science for society]}else if profile=="device"{[The Bigger Picture]}else{[The bigger picture]}
  let size=11pt
  let lead=6.6pt
  let aff(a)=a.at("affiliation_list",default:()).map(u=>{let n=u.at("name",default:"");
let x=authors.map(a=>a.at("affiliation_list",default:())).flatten().find(v=>v.at("name",default:"")==n and v.at("name_en",default:"") not in ("",none));
if x!=none{x.name_en}else{n}}).filter(s=>s not in ("",none)).dedup()
  let places=authors.map(aff).flatten().dedup()
  let assignees=authors.filter(a=>a.at("lead_contact",default:false))
  let corr=authors.filter(a=>a.at("corresponding",default:false) or a in assignees)
  let moves=authors.filter(a=>a.at("present_address",default:"")!="")
  let equal=authors.filter(a=>a.at("equal_contribution",default:false))
  let senior=authors.filter(a=>a.at("senior_author",default:false))
  let address-n(a)=str(places.len()+moves.position(b=>a==b)+1)
  let eq-n=places.len()+moves.len()+1
  let senior-n=eq-n+if equal.len()>0 {1} else {0}
  let lead-n=senior-n+if senior.len()>0 {1} else {0}
  let mark(a)={
    let m=aff(a).map(s=>str(places.position(b=>b==s)+1))
    if a in moves {m.push(address-n(a))}
    if a in equal {m.push(str(eq-n))}
    if a in senior {m.push(str(senior-n))}
    if a in assignees {m.push(str(lead-n))}
    if a in corr {m.push("*" * (corr.position(b=>b==a)+1))}
    m.join(",")
  }
  set document(title:meta.title,author:names,keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:1in,numbering:"1")
  set text(font:latin-sans,size:size,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  set par.line(numbering:if g("line_numbers",d:false) and mode in ("initial","final","complete"){"1"}else{none},number-align:right,number-margin:left)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(size:size,style:"italic")
  show heading.where(level:3):set text(size:size,weight:"regular")
  set figure(gap:6pt)
  show figure:set par.line(numbering:none)
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",supplement:[Equation])
  set footnote.entry(separator:none)
  show footnote.entry:f=>context{if not query(<physical-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<physical-hidden-note>).any(m=>m.value==f.note.location()) and not query(<physical-inline-note>).any(m=>m.value==f.note.location()){f}}
  let inline(f)=context{text(" ");[(#f.body)#metadata(f.location())<physical-inline-note>]}
  let symbol(n)=numbering("a",n)
  let table-body(body)=context{
    let start=here()
    counter("physical-table-note").update(0)
    {
      show footnote:f=>{
        counter("physical-table-note").step()
        context{
          let mark=symbol(counter("physical-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<physical-table-note>]
        }
      }
      body
    }
    context for m in query(selector(<physical-table-note>).after(start).before(here())){
      block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
    }
  }
  let capture(content,visible:true,images:true)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      if f.kind==image and not images{f;return}
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes}))<physical-art>])
      if visible{block(width:100%,align(center,[#if f.kind==table{[Table #n at end of manuscript]}else{[Figure #n supplied separately]}]))}
    }
    show table:tab=>{
      pdf.artifact([#metadata((kind:table,n:none,body:tab,title:none,note:none,translated:none,footnotes:none))<physical-art>])
      if visible{block(width:100%,align(center,[Table at end of manuscript]))}
    }
    if not visible{
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<physical-hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let replay(kind,images:false,captions:true)=context{
    let items=query(<physical-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      let cap=if has(x.title){block(width:100%,above:lead,below:lead,sticky:true,[#strong[#if kind==table{[Table]}else{[Figure]} #x.n.] #x.title])}
      if kind==table{cap;table-body(x.body)}
      else{if images{if mode=="figures" and i>0{pagebreak(weak:true)};block(sticky:true,align(center,x.body))};if captions{cap}}
      if captions and has(x.note){x.note;parbreak()}
      if captions and has(x.translated){x.translated}
      if captions and has(x.footnotes){x.footnotes}
    }
  }

  let front()=block({
    set par(justify:false,first-line-indent:0pt,leading:7pt,spacing:5pt)
    block(sticky:named and names.len()>0,text(size:18pt,weight:"bold",meta.title))
    if named and names.len()>0 {
      v(5pt)
      block(text(size:11pt,authors.map(a=>[#a.name#if mark(a)!="" {super(mark(a))}]).join(", ",last:", and ")))
      set par(leading:4pt,spacing:4pt,first-line-indent:0pt,justify:false)
      for (i,a) in places.enumerate() {block(text(size:9pt)[#super(str(i+1)) #a])}
      for a in moves {block(text(size:9pt)[#super(address-n(a)) Present address: #a.present_address])}
      if equal.len()>0 {block(text(size:9pt)[#super(str(eq-n)) These authors contributed equally])}
      if senior.len()>0 {block(text(size:9pt)[#super(str(senior-n)) #if senior.len()==1 {[Senior author]} else {[Senior authors]}])}
      if assignees.len()>0 {block(text(size:9pt)[#super(str(lead-n)) Lead contact])}
      for (i,a) in corr.enumerate() {
        let e=a.at("email",default:"")
        if e!="" {block(text(size:9pt)[#("*"*(i+1))Correspondence: #link("mailto:"+e,e)])}
      }
      for a in authors {if has(a.at("note",default:"")){block(text(size:9pt,[#a.name: #a.note]))}}
      if has(s("author-note")) {block(text(size:9pt,s("author-note")))}
    }
  })

  let sub(k,t,l:1,required:false)=if has(s(k)) or required{heading(level:l,numbering:none,t);if has(s(k)){s(k);parbreak()}}
  let safe(k)=if named{k}else{k+"-blind"}
  let body()={
    show footnote:inline
    let nodes=if has(s("body")){s("body").at("children",default:(s("body"),))}else{()}
    let titles=([Methods],[Materials and methods],[Materials and Methods],[Experimental procedures],[Experimental Procedures],[METHODS])
    let starts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).depth==1)
    let method=()
    if starts.len()==0{nodes.join()}
    else{
      nodes.slice(0,starts.first()).join()
      for (i,k) in starts.enumerate(){
        let chunk=nodes.slice(k,starts.at(i+1,default:nodes.len()))
        if nodes.at(k).body in titles{method+=chunk}else{chunk.join()}
      }
    }
    sub("limitations",[Limitations of the study],l:2)
    if method.len()>0{method.join()}
    if has(s("methods")) or has(s("experimental-procedures")){
      if method.len()==0{heading(numbering:none,[Methods])}
      s("methods");s("experimental-procedures")
    }
    s("tables");s("figures")
  }
  let supp()={
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"S1.1",supplement:[Section])
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    s("appendix");s("supplementary")
  }
  let hidden-supp()={
    show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect).or(figure).or(table):none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<physical-hidden-note>])}
    set heading(bookmarked:false,outlined:false)
    pdf.artifact(supp())
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:6mm)}else{s("bib_manual")}
  }
  let graphic()=if has(s("graphical-abstract")){set figure(numbering:none,supplement:none);s("graphical-abstract")}
  let highlights()={sub("highlights",[Highlights]);sub("in-brief",[eTOC blurb])}
  if mode in ("figures","tables","captions"){
    set heading(bookmarked:false,outlined:false)
    show footnote.entry:none
    capture(body(),visible:false)
    if mode=="figures"{replay(image,images:true,captions:false)}else if mode=="tables"{replay(table);sub("key-resources-table",[Key resources table])}
    else{heading(numbering:none,[Figure and scheme titles and legends]);replay(image,images:false);s("figure-legends")}
    return
  }
  if mode=="graphical-abstract"{graphic();return}
  if mode=="highlights"{highlights();return}
  if mode=="cover"{if named{sub("cover-letter",[Cover letter])};return}
  if mode=="response"{if named{sub("reviewer-response",[Response to reviewers])};return}
  if mode=="supplement"{front();heading(numbering:none,[Supplemental information]);supp();refs();return}
  front()
  sub("abstract",[Summary])
  if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
  if has(s("impact-statement")){
    block(width:100%,stroke:.6pt,inset:8pt,breakable:true,[
      #strong(impact)
      #parbreak()
      #s("impact-statement")
    ])
  }
  capture(body(),images:separate)
  if separate or (named and (has(s("lead-contact")) or assignees.len()>0)) or ("resource-availability","materials-availability","data-availability").any(k=>has(s(safe(k)))){
    heading[Resource availability]
    s(safe("resource-availability"))
    if named{
      heading(level:2)[Lead contact]
      if has(s("lead-contact")){s("lead-contact")}
      else{for a in assignees{block([#a.name#if has(a.at("email",default:"")){[, #link("mailto:"+a.email,a.email)]}])}}
    }
    sub(safe("materials-availability"),[Materials availability],l:2,required:separate)
    sub(safe("data-availability"),[Data and code availability],l:2,required:separate)
  }
  if named and (has(s("acknowledgements")) or has(s("funding"))){heading[Acknowledgments];s("acknowledgements");s("funding")}
  if named and (has(s("credit")) or has(s("author-contributions"))){heading[Author contributions];s("credit");s("author-contributions")}
  else if named and separate{heading[Author contributions]}
  if has(s(safe("competing-interests"))){sub(safe("competing-interests"),[Declaration of interests])}
  else if g("no_competing_interests",d:false){heading[Declaration of interests];[The authors declare no competing interests.]}
  else if separate{heading[Declaration of interests]}
  sub(safe("ai-declaration"),[Declaration of generative AI and AI-assisted technologies in the manuscript preparation process])
  if has(s("supplemental-information")) or has(s("supplement-legend")) or (separate and (has(s("appendix")) or has(s("supplementary")))){
    heading[Supplemental information]
    s("supplemental-information");s("supplement-legend")
    if separate and (has(s("appendix")) or has(s("supplementary"))) and not has(s("supplemental-information")) and not has(s("supplement-legend")){block([Document S1. Supplemental information supplied separately.])}
  }
  if separate{
    context if query(<physical-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){heading[Figure and scheme titles and legends];replay(image,images:false);s("figure-legends")}
  }else{sub("figure-legends",[Figure and scheme titles and legends])}
  context if query(<physical-art>).any(m=>m.value.kind==table){heading[Tables];replay(table)}
  if has(s("resource-identification")){sub("resource-identification",[Resource identification initiative])}
  sub("key-resources-table",[Key resources table])
  if separate and (has(s("appendix")) or has(s("supplementary"))){hidden-supp()}
  refs()
  if separate{
    if has(s("highlights")) or has(s("in-brief")){block([Highlights and eTOC blurb are supplied separately.])}
    if has(s("graphical-abstract")){block([Graphical abstract is supplied separately.])}
  }else{
    if has(s("appendix")) or has(s("supplementary")){pagebreak(weak:true);heading[Supplemental information];supp()}
    if has(s("highlights")) or has(s("in-brief")){pagebreak(weak:true);highlights()}
    if has(s("graphical-abstract")){pagebreak(weak:true);heading[Graphical abstract];graphic()}
  }
  if mode=="complete" and named{sub("cover-letter",[Cover letter]);sub("reviewer-response",[Response to reviewers])}
  else if named{
    if has(s("cover-letter")){block([Cover letter supplied separately.])}
    if has(s("reviewer-response")){block([Response to reviewers supplied separately.])}
  }
}

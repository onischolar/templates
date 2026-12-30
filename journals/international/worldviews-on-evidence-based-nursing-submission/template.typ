#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let size=12pt
  let lead=15.6pt
  set document(title:meta.title,author:au.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:size,top-edge:1em,bottom-edge:0pt,lang:"en",region:"US")
  set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set text(size:size,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set footnote.entry(separator:none)
  show footnote.entry:f=>context{if not query(<wvn-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<wvn-hidden-note>).any(m=>m.value==f.note.location()) and not query(<wvn-inline-note>).any(m=>m.value==f.note.location()){f}}
  let inline-note(f)=context{[ (#f.body)#metadata(f.location())<wvn-inline-note>]}
  let symbol(n)=numbering("a",n)
  let table-body(body)=context{
    let start=here()
    counter("wvn-table-note").update(0)
    {
      show footnote:f=>{
        counter("wvn-table-note").step()
        context{
          let mark=symbol(counter("wvn-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<wvn-table-note>]
        }
      }
      body
    }
    context for m in query(selector(<wvn-table-note>).after(start).before(here())){
      block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
    }
  }
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,align(center,text(size:size,weight:"bold",meta.title)))}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let affs=au.map(units).flatten().dedup()
  let identity()=if named and au.len()>0{
    set par(first-line-indent:0pt)
    for a in au{
      block([*#a.name*#if has(a.at("present_address",default:"")){footnote(numbering:"*",[Present address of #a.name: #a.present_address])}])
      for v in (units(a).join("; "),a.at("address",default:""),a.at("email",default:""),a.at("orcid",default:""),a.at("note",default:"")){
        if has(v){block(v)}
      }
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
  }
  let sec(label,k)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let field(label,k)=if has(g(k)){block([#strong(label): #g(k)])}
  let safe(k)=if named{k}else{k+"-blind"}
  let titlepage()={
    set par(first-line-indent:0pt)
    title();identity()
    if named{
      field([Running title],"running_title")
      field([Article type],"article_type")
      if has(s("acknowledgements")) or has(s("funding")){
        heading(numbering:none,[Acknowledgments])
        if has(s("acknowledgements")){s("acknowledgements");parbreak()}
        if has(s("funding")){block([*Funding:* #s("funding")])}
      }
      sec([Author contributions],"author-contributions")
      sec([Conflicts of interest],"competing-interests")
      if not has(s("competing-interests")) and g("no_conflict",d:false){block([*Conflicts of interest:* None declared.])}
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let support(visible:true)={
    counter(heading).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    set figure(numbering:n=>context numbering("A.1",calc.max(1,counter(heading).get().first()),n))
    set math.equation(numbering:n=>context [(#numbering("A.1",calc.max(1,counter(heading).get().first()),n))])
    show heading.where(level:1):h=>context{
      if visible{block(width:100%,sticky:true,[Appendix #counter(heading).display("A"). #h.body])}
    }
    if has(s("appendix")){s("appendix")}
    if has(s("supplement")){s("supplement")}
  }
  let capture(content,visible:true)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes}))<wvn-art>])
      if visible{block(width:100%,align(center,[#if f.kind==table{[Table #n at end of manuscript]}else{[Figure #n supplied separately]}]))}
    }
    show table:tab=>{
      pdf.artifact([#metadata((kind:table,n:none,body:tab,title:none,note:none,translated:none,footnotes:none))<wvn-art>])
      if visible{block(width:100%,align(center,[Table at end of manuscript]))}
    }
    content
  }
  let replay(kind,images:false,captions:true)=context{
    let items=query(<wvn-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      let cap=if has(x.title){block(width:100%,above:lead,below:lead,sticky:true,{set par(first-line-indent:0pt);strong([#if kind==table{[Table]}else{[Figure]} #x.n]);linebreak();emph(x.title)})}
      if kind==table{cap;table-body(x.body)}
      else{if images{if mode=="figures" and i>0{pagebreak(weak:true)};block(sticky:true,align(center,x.body))};if captions{cap}}
      if captions and has(x.note){x.note;parbreak()}
      if captions and has(x.translated){x.translated}
      if captions and has(x.footnotes){x.footnotes}
    }
  }
  let action-box()=if has(s("linking-evidence-to-action")){
    if mode in ("figures","tables"){s("linking-evidence-to-action");return}
    block(width:100%,stroke:.6pt,inset:8pt,above:lead,below:lead,breakable:true,{
      set par(first-line-indent:0pt)
      strong([Linking Evidence to Action]);parbreak()
      s("linking-evidence-to-action")
    })
  }
  let body()={
    let pieces=if has(s("body")){s("body").at("children",default:(s("body"),))}else{()}
    let method-names=("Methods","Method","Materials and Methods","Materials and methods","Methodology")
    let discussion-names=("Discussion","Results and discussion","Results and Discussion")
    let method=pieces.position(h=>h.func()==heading and h.depth==1 and method-names.any(x=>h.body==text(x)))
    let discussion=pieces.position(h=>h.func()==heading and h.depth==1 and discussion-names.any(x=>h.body==text(x)))
    let end(i)=if i==none{pieces.len()}else{let k=range(i+1,pieces.len()).find(j=>pieces.at(j).func()==heading and pieces.at(j).depth==1);if k==none{pieces.len()}else{k}}
    let extra()={
      if has(s(safe("ethics-statement"))){block([*Ethical approval:* #s(safe("ethics-statement"))])}
      if has(s(safe("consent"))){block([*Informed consent:* #s(safe("consent"))])}
    }
    let m-end=end(method);let d-end=end(discussion)
    for i in range(pieces.len()+1){
      if i==m-end{extra()}
      if i==d-end{action-box()}
      if i < pieces.len(){pieces.at(i)}
    }
  }
  let hidden-support()={
    show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect).or(figure).or(table):none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<wvn-hidden-note>])}
    pdf.artifact(support(visible:false))
  }
  if mode=="title-page"{titlepage();return}
  if mode=="supplement"{
    title();identity();heading(numbering:none,[Supporting information])
    show footnote:inline-note
    support();return
  }
  if mode in ("figures","tables"){
    set heading(bookmarked:false,outlined:false)
    show footnote.entry:none
    set footnote.entry(separator:none)
    {
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<wvn-hidden-note>])}
      pdf.artifact(capture({body();s("figures");s("tables")},visible:false))
    }
    if mode=="figures"{replay(image,images:true,captions:false)}else{replay(table)}
    return
  }
  if named{titlepage();if au.len()>0 and (has(s("body")) or has(s("abstract"))){pagebreak(weak:true);title()}}else{title()}
  let abs-parts=(("abstract-background",[Significance/Background]),("abstract-aims",[Aims]),("abstract-methods",if g("article_type") in ("Evidence-Based Practice / Quality Improvement","Teaching EBP"){[Implementation procedure]}else{[Methods]}),("abstract-results",if g("article_type") in ("Evidence-Based Practice / Quality Improvement","Teaching EBP"){[Outcomes]}else{[Results/Findings]}),("abstract-linking-evidence",[Linking Evidence to Action]))
  {
    show footnote:inline-note
    if has(s("abstract")) or abs-parts.any(x=>has(s(x.first()))){
      heading(numbering:none,[Abstract])
      for (k,label) in abs-parts{
        if has(s(k)){block(width:100%,[#strong(label): #s(k)])}
      }
      if has(s("abstract")){s("abstract")}
    }
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
    capture({body();s("figures");s("tables")})
    if not named{
      sec([Acknowledgments],"acknowledgements-blind")
      sec([Funding],"funding-blind")
      sec([Conflicts of interest],"competing-interests-blind")
      if not has(s("competing-interests-blind")) and g("no_conflict",d:false){block([*Conflicts of interest:* None declared.])}
    }
    sec([Data Availability Statement],safe("data-availability"))
    sec([Use of generative AI],safe("ai-declaration"))
  }
  if mode!="complete" and (has(s("appendix")) or has(s("supplement"))){
    set heading(bookmarked:false,outlined:false)
    hidden-support()
    block([Supporting information is supplied separately.])
  }
  refs()
  context if query(<wvn-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){
    pagebreak(weak:true);heading(numbering:none,[Figure legends])
    replay(image,images:false)
    if has(s("figure-legends")){s("figure-legends")}
  }
  replay(table)
  if mode=="complete"{
    context if query(<wvn-art>).any(m=>m.value.kind==image){pagebreak(weak:true);replay(image,images:true,captions:false)}
    if has(s("appendix")) or has(s("supplement")){
      pagebreak(weak:true);heading(numbering:none,[Supporting information])
      show footnote:inline-note
      support()
    }
  }
}

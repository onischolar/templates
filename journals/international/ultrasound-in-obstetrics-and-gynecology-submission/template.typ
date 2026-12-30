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
  set page(paper:"a4",margin:1in,numbering:"1")
  set text(font:latin-serif,size:size,top-edge:1em,bottom-edge:0pt,lang:"en",region:"US")
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set text(size:size,weight:"bold")
  show heading:set block(above:12pt,below:6pt,sticky:true)
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if g("line_numbers",d:true)
  show figure:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  show raw:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  set table(stroke:(x:none,y:.45pt),align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show footnote:f=>[ (#f.body)]
  show footnote.entry:none
  set footnote.entry(separator:none)
  let symbols=("*","†","‡","§","¶")
  let symbol(n)=symbols.at(calc.rem(n - 1,symbols.len())) * (calc.floor((n - 1)/symbols.len())+1)
  let table-body(body)=context{
    let start=here()
    counter("uog-table-note").update(0)
    {
      show footnote:f=>{
        counter("uog-table-note").step()
        context{
          let mark=symbol(counter("uog-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<uog-table-note>]
        }
      }
      body
    }
    context for m in query(selector(<uog-table-note>).after(start).before(here())){
      block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
    }
  }
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:size,weight:"bold",meta.title))}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let affs=au.map(units).flatten().dedup()
  let identity()=if named and au.len()>0{
    block(width:100%,below:6pt,sticky:true,au.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(affs.position(x=>x==u)+1)).join(","))}#if a.at("equal_contribution",default:false){super("#")}#if a.at("corresponding",default:false){super("*")}]).join(", "))
    for (i,u) in affs.enumerate(){block([#super(str(i+1)) #u])}
    let equal=au.filter(a=>a.at("equal_contribution",default:false))
    if equal.len()>0{block([#equal.map(a=>a.name).join(", ",last:" and ") contributed equally to this work.])}
    for a in au{
      for (label,v) in (([Email],a.at("email",default:"")),([ORCID],a.at("orcid",default:"")),([Present address],a.at("present_address",default:"")),([Address],a.at("address",default:"")),([Author note],a.at("note",default:""))){
        if has(v){block([#a.name, #label: #v])}
      }
    }
  }
  let sec(label,k)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let sub(label,k)=if has(s(k)){block([#strong(label): #s(k)])}
  let field(label,k)=if has(g(k)){block([#strong(label): #g(k)])}
  let safe(k)=if named{k}else{k+"-blind"}
  let titlepage()={
    title();identity()
    if has(g("article_type")){field([Article type],"article_type")}
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:6mm)}else{s("bib_manual")}
  }
  let support(visible:true)={
    counter(heading).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"S1.1",supplement:[Appendix])
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    show heading.where(level:1):h=>context{
      if visible{block(width:100%,sticky:true,[Appendix #counter(heading).display("S1"). #h.body])}
    }
    if has(s("appendix")){s("appendix")}
    if has(s("supplement")){s("supplement")}
  }
  let capture(content,visible:true)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes}))<uog-art>])
      if visible{block(width:100%,align(center,[#if f.kind==table{[Table #n at end of manuscript]}else{[Figure #n supplied separately]}]))}
    }
    show table:tab=>{
      pdf.artifact([#metadata((kind:table,n:none,body:tab,title:none,note:none,translated:none,footnotes:none))<uog-art>])
      if visible{block(width:100%,align(center,[Table at end of manuscript]))}
    }
    content
  }
  let replay(kind,images:false,captions:true)=context{
    let items=query(<uog-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      let cap=if has(x.title){block(width:100%,above:lead,below:lead,sticky:true,[#strong[#if kind==table{[Table]}else{[Figure]} #x.n.] #x.title])}
      if kind==table{pagebreak(weak:true);cap;table-body(x.body)}
      else{if images{if mode=="figures" and i>0{pagebreak(weak:true)};block(sticky:true,align(center,x.body))};if captions{cap}}
      if captions and has(x.note){x.note;parbreak()}
      if captions and has(x.translated){x.translated}
      if captions and has(x.footnotes){x.footnotes}
    }
  }
  let body()={
    let methods=("Methods","Materials and Methods","Materials and methods","Method")
    let pieces=if has(s("body")){s("body").at("children",default:(s("body"),))}else{()}
    let at=pieces.position(h=>h.func()==heading and h.depth==1 and methods.any(m=>h.body==text(m)))
    let extra()={
      sub([Ethical approval],safe("ethics-statement"))
      sub([Informed consent],safe("consent"))
      field([Trial registration],"trial_registration")
    }
    if has(s(safe("ethics-statement"))) or has(s(safe("consent"))) or has(g("trial_registration")){
      if at==none{pieces.join();extra()}
      else{
        let cut=range(at+1,pieces.len()).find(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
        let end=if cut==none{pieces.len()}else{cut}
        pieces.slice(0,end).join();extra();pieces.slice(end).join()
      }
    }else{pieces.join()}
  }
  let hidden-support()={
    show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect).or(figure).or(table):none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<uog-hidden-note>])}
    pdf.artifact(support(visible:false))
  }
  if mode=="cover-letter"{title();identity();sec([Cover letter],"cover-letter");return}
  if mode=="supplement"{
    set par.line(numbering:none)
    title();identity();heading(numbering:none,[Supporting information])
    support();return
  }
  if mode=="figures"{
    set par.line(numbering:none)
    set heading(bookmarked:false,outlined:false)
    set footnote.entry(separator:none)
    {
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<uog-hidden-note>])}
      pdf.artifact(capture({body();s("figures");s("tables")},visible:false))
    }
    replay(image,images:true,captions:false);return
  }
  let abs=(("abstract-objectives",[Objectives]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
  let main-present=has(s("abstract")) or abs.any(x=>has(s(x.first()))) or ("body","bibliography","bib_manual","appendix","supplement","figures","tables","figure-legends","acknowledgements","funding","author-contributions","collaborators","cover-letter",safe("competing-interests"),safe("data-availability"),safe("ai-declaration"),safe("ethics-statement"),safe("consent")).any(k=>has(s(k)))
  titlepage()
  if main-present{
    pagebreak(weak:true)
    if has(s("abstract")) or abs.any(x=>has(s(x.first()))){
      heading(numbering:none,[Abstract])
      for (k,label) in abs{
        if has(s(k)){block(width:100%,[#strong(label): #s(k)])}
      }
      if has(s("abstract")){s("abstract")}
    }
    {
      capture({body();s("figures");s("tables")})
    }
    let ack=(if named{"acknowledgements"}else{""},if named{"funding"}else{""},safe("competing-interests"),safe("ai-declaration"))
    if ack.any(k=>has(s(k))) or named and g("no_conflict",d:false){
      heading(numbering:none,[Acknowledgments])
      if named{if has(s("acknowledgements")){s("acknowledgements");parbreak()};sub([Funding],"funding")}
      sub([Conflicts of interest],safe("competing-interests"))
      if named and not has(s("competing-interests")) and g("no_conflict",d:false){block([*Conflicts of interest:* None declared.])}
      sub([Use of generative AI],safe("ai-declaration"))
    }
    if named{sec([Author contributions],"author-contributions");sec([Collaborators],"collaborators")}
    sec([Data Availability Statement],safe("data-availability"))
    if mode!="complete" and (has(s("appendix")) or has(s("supplement"))){
      set heading(bookmarked:false,outlined:false)
      hidden-support()
      block([Supporting information is supplied separately.])
    }
    refs()
    context if query(<uog-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true)
      heading(numbering:none,[Figure legends])
      replay(image,images:false)
      if has(s("figure-legends")){s("figure-legends")}
    }
    replay(table)
    if mode=="complete"{
      context if query(<uog-art>).any(m=>m.value.kind==image){pagebreak(weak:true);replay(image,images:true,captions:false)}
      if has(s("appendix")) or has(s("supplement")){pagebreak(weak:true);heading(numbering:none,[Supporting information]);support()}
      if named and has(s("cover-letter")){pagebreak(weak:true);sec([Cover letter],"cover-letter")}
    }else if named and has(s("cover-letter")){block([Cover letter is supplied separately.])}
  }
}

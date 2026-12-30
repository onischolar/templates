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
  set page(paper:"us-letter",margin:1in,numbering:"1")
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
  show footnote.entry:f=>context{if not query(<arth-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<arth-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let symbols=("*","†","‡","§","||","¶")
  let symbol(n)=symbols.at(calc.rem(n - 1,symbols.len())) * (calc.floor((n - 1)/symbols.len())+1)
  let table-body(body)=context{
    let start=here()
    counter("arth-table-note").update(0)
    {
      show footnote:f=>{
        counter("arth-table-note").step()
        context{
          let mark=symbol(counter("arth-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<arth-table-note>]
        }
      }
      body
    }
    context for m in query(selector(<arth-table-note>).after(start).before(here())){
      block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
    }
  }
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:size,weight:"bold",meta.title))}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let affs=au.map(units).flatten().dedup()
  let identity()=if named and au.len()>0{
    block(width:100%,below:6pt,sticky:true,au.map(a=>[#a.name#if has(a.at("degree",default:"")){[, #a.degree]}#if units(a).len()>0{super(units(a).map(u=>str(affs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}]).join(", "))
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
  let field(label,k)=if has(g(k)){block([#strong(label): #g(k)])}
  let safe(k)=if named{k}else{k+"-blind"}
  let titlepage()={
    set par.line(numbering:none)
    title()
    identity()
    if named{
      sec([Author degrees],"author-degrees")
      field([Article type],"article_type")
      field([Corresponding author postal address],"correspondence_address")
      field([Corresponding author telephone],"correspondence_phone")
      field([Word count],"word_count")
      field([Figure count],"figure_count")
      field([Table count],"table_count")
      field([Running title],"running_title")
      field([Trial registration],"trial_registration")
      sec([Institutional review board information],"ethics-statement")
      sec([Acknowledgments],"acknowledgements")
      sec([Funding],"funding")
      sec([Author contributions],"author-contributions")
      sec([Conflicts of interest],"competing-interests")
      if not has(s("competing-interests")) and g("no_conflict",d:false){block([*Conflicts of interest:* None declared.])}
      sec([Cover letter],"cover-letter")
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:6mm)}else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context{
      counter(math.equation).update(0)
      block(width:100%,sticky:true,[Appendix #counter(heading).display("A"). #h.body])
    }
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
  let capture(content,visible:true)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes}))<arth-art>])
      if visible{block(width:100%,align(center,[#if f.kind==table{[Table #n at end of manuscript]}else{[Figure #n supplied separately]}]))}
    }
    show table:tab=>{
      pdf.artifact([#metadata((kind:table,n:none,body:tab,title:none,note:none,translated:none,footnotes:none))<arth-art>])
      if visible{block(width:100%,align(center,[Table at end of manuscript]))}
    }
    content
  }
  let replay(kind,images:false,captions:true)=context{
    let items=query(<arth-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      let cap=if has(x.title){block(width:100%,above:lead,below:lead,sticky:true,[#strong[#if kind==table{[Table]}else{[Figure]} #x.n.] #x.title])}
      if kind==table{cap;table-body(x.body)}
      else{if images{if mode=="figures" and i>0{pagebreak(weak:true)};block(sticky:true,align(center,x.body))};if captions{cap}}
      if captions and has(x.note){x.note;parbreak()}
      if captions and has(x.translated){x.translated}
      if captions and has(x.footnotes){x.footnotes}
    }
  }
  let body()=if has(s("body")){s("body")}
  if mode=="title-page"{titlepage();return}
  if mode=="supplement"{
    set par.line(numbering:none)
    title();identity();sec([Supplementary material],"supplement");return
  }
  if mode=="figures"{
    set par.line(numbering:none)
    set heading(bookmarked:false,outlined:false)
    set footnote.entry(separator:none)
    {
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<arth-hidden-note>])}
      pdf.artifact(capture({body();s("figures");s("tables");appendix()},visible:false))
    }
    replay(image,images:true,captions:false);return
  }
  let abs=(("abstract-purpose",[Purpose]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]),("abstract-level-of-evidence",[Level of Evidence]),("abstract-clinical-relevance",[Clinical Relevance]))
  let main-present=has(s("abstract")) or abs.any(x=>has(s(x.first()))) or has(s("body")) or has(s("bibliography")) or has(s("bib_manual")) or has(s("appendix")) or has(s("figures")) or has(s("tables")) or ("figure-legends","video-legends","supplement",safe("data-availability"),safe("ai-declaration")).any(k=>has(s(k))) or meta.keywords_list.len()>0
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
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
    capture({body();s("figures");s("tables")})
    sec([Data Availability Statement],safe("data-availability"))
    sec([Declaration of Generative AI and AI-assisted technologies in the writing process],safe("ai-declaration"))
    capture(appendix())
    refs()
    context if query(<arth-art>).any(m=>m.value.kind==image) or has(s("figure-legends")) or has(s("video-legends")){heading(numbering:none,[Figure and Video Legends])}
    replay(image,images:false)
    if has(s("figure-legends")){s("figure-legends")}
    sec([Video legends],"video-legends")
    replay(table)
    if mode=="complete"{replay(image,images:true,captions:false);sec([Supplementary material],"supplement")}
    else if has(s("supplement")){block([Supplementary material is supplied separately.])}
  }
}

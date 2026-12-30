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
  let lead=if g("spacing",d:"double")=="one-half"{8.7pt}else{15.6pt}
  set document(title:meta.title,author:au.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:25mm,numbering:none)
  set text(font:latin-serif,size:size,top-edge:1em,bottom-edge:0pt,lang:"en",region:"US")
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:true)
  set heading(numbering:none)
  show heading:set text(size:14pt,weight:"bold")
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(size:13pt,weight:"bold")
  show heading.where(level:3):set text(size:12pt,weight:"bold")
  show heading.where(level:4):set text(size:12pt,weight:"bold")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  set table(stroke:(x:none,y:.45pt),align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show footnote.entry:f=>context{if not query(<nrr-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<nrr-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let symbols=("*","†","‡","§","||","¶")
  let symbol(n)=symbols.at(calc.rem(n - 1,symbols.len())) * (calc.floor((n - 1)/symbols.len())+1)
  let table-body(body)=context{
    let start=here()
    counter("nrr-table-note").update(0)
    {
      show footnote:f=>{
        counter("nrr-table-note").step()
        context{
          let mark=symbol(counter("nrr-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<nrr-table-note>]
        }
      }
      body
    }
    context for m in query(selector(<nrr-table-note>).after(start).before(here())){
      block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
    }
  }
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:14pt,weight:"bold",meta.title))}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let affs=au.map(units).flatten().dedup()
  let identity()=if named and au.len()>0{
    block(width:100%,below:6pt,sticky:true,au.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(affs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}]).join(", "))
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
  let private-sec()=if named{
    sec([Acknowledgements],"acknowledgements")
    sec([Author contributions],"author-contributions")
    sec([Conflicts of interest],"competing-interests")
    sec([Financial support],"funding")
    sec([Institutional review board statement],"ethics-statement")
    if not has(s("competing-interests")) and g("no_conflict",d:false){block([*Conflicts of interest:* None declared.])}
  }
  let titlepage()={
    title()
    identity()
    if named{
      field([Corresponding author postal address],"correspondence_address")
      field([Corresponding author degree],"correspondence_degree")
      field([Corresponding author telephone],"correspondence_phone")
      field([Corresponding author fax],"correspondence_fax")
      field([Main-text word count],"word_count")
      field([Running title],"running_title")
      field([Trial registration],"trial_registration")
      private-sec()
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
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:n=>context numbering("A.1",counter(heading).get().first(),n))
    s("appendix")
  }
  let capture(content,visible:true)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes}))<nrr-art>])
      if visible{block(width:100%,align(center,[#if f.kind==table{[Table #n at end of manuscript]}else{[Figure #n supplied separately]}]))}
    }
    show table:tab=>{
      pdf.artifact([#metadata((kind:table,n:none,body:tab,title:none,note:none,translated:none,footnotes:none))<nrr-art>])
      if visible{block(width:100%,align(center,[Table at end of manuscript]))}
    }
    content
  }
  let replay(kind,images:false)=context{
    let items=query(<nrr-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      let cap=if has(x.title){block(width:100%,above:6pt,below:6pt,sticky:true,[#strong[#if kind==table{[Table]}else{[Figure]} #x.n.] #x.title])}
      if kind==table{cap;table-body(x.body)}
      else{if images{if mode=="figures" and i>0{pagebreak(weak:true)};block(sticky:true,align(center,x.body))};cap}
      if has(x.note){x.note;parbreak()}
      if has(x.translated){x.translated}
      if has(x.footnotes){x.footnotes}
    }
  }
  let body()={
    let methods=("Methods","Method","Materials and Methods","Materials and methods")
    let pieces=if has(s("body")){s("body").at("children",default:(s("body"),))}else{()}
    let at=pieces.position(h=>h.func()==heading and h.depth==1 and methods.any(m=>h.body==text(m)))
    let ethics=s(safe("ethics-statement"))
    let ai=s(safe("ai-declaration"))
    let extra()={if has(ethics){heading(level:2,numbering:none,[Ethics]);ethics};if has(s(safe("consent"))){sec([Informed consent],safe("consent"))}}
    if has(ethics) or has(s(safe("consent"))){
      if at==none{if has(s("body")){s("body")};heading(numbering:none,[Methods statements]);extra()}
      else{let cut=range(at+1,pieces.len()).find(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
        let end=if cut==none{pieces.len()}else{cut}
        pieces.slice(0,end).join();extra();pieces.slice(end).join()}
    }else if has(s("body")){s("body")}
  }
  if mode=="title-page"{titlepage();return}
  if mode=="supplement"{title();identity();sec([Additional files],"supplement");appendix();if has(s("appendix")){refs()};return}
  if mode=="figures"{
    set heading(bookmarked:false,outlined:false)
    set footnote.entry(separator:none)
    {
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<nrr-hidden-note>])}
      pdf.artifact(capture({body();s("figures");s("tables")},visible:false))
    }
    replay(image,images:true);sec([Additional figure legends],"figure-legends");return
  }
  if mode=="complete" and named{
    titlepage()
    if au.len()>0 or has(s("cover-letter")) or has(s("funding")){pagebreak(weak:true)}
  }else{
    title()
    identity()
  }
  if mode=="complete" and named and au.len()==0 and not has(s("cover-letter")) and not has(s("funding")){}else if mode=="complete" and named{title()}
  if has(s("graphical-abstract")){
    heading(numbering:none)[Graphical Abstract]
    {set figure(numbering:none,supplement:none);s("graphical-abstract")}
    counter(figure.where(kind:image)).update(0)
  }
  sec([Abstract],"abstract")
  field([Trial registration],"trial_registration")
  if meta.keywords_list.len()>0{block([*Key words:* #meta.keywords_list.join("; ")])}
  capture({body();s("figures");s("tables")})
  if named and mode=="main" and (has(g("correspondence_address")) or has(g("correspondence_degree")) or has(g("correspondence_fax")) or has(g("correspondence_phone")) or has(g("word_count")) or has(g("running_title")) or has(s("cover-letter"))){block([Additional author information is supplied on the title page.])}
  if named{
    sec([Acknowledgements],"acknowledgements")
    sec([Author contributions],"author-contributions")
    sec([Conflicts of interest],"competing-interests")
    if not has(s("competing-interests")) and g("no_conflict",d:false){block([*Conflicts of interest:* None declared.])}
    sec([Financial support],"funding")
  }else{sec([Conflicts of interest],"competing-interests-blind")}
  sec([Institutional review board statement],safe("ethics-statement"))
  sec([Reporting statement],"reporting-statement")
  sec([Biostatistics statement],"biostatistics")
  sec([Declaration of AI and AI-assisted technologies in the writing process],safe("ai-declaration"))
  sec([Data availability statement],safe("data-availability"))
  if mode=="complete"{capture(appendix());sec([Additional files],"supplement")}
  else if has(s("appendix")) or has(s("supplement")){block([Additional files are supplied separately.])}
  refs()
  replay(table)
  replay(image,images:mode=="complete")
  sec([Additional figure legends],"figure-legends")
}

#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ])
  let au=meta.authors
  let local=meta.lang_code=="en"
  let T(en,l)=if local{l}else{en}
  let F=T("Figure","Figure")
  let TB=T("Table","Table")
  set document(title:meta.title,author:if meta.is_blind{()}else{au.map(a=>a.name)})
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:meta.lang_code)
  set par(justify:true,first-line-indent:(amount:0pt,all:true),leading:8.7pt,spacing:8.7pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:13.8pt,below:8.7pt)
  show heading.where(level:2):set text(size:12pt,style:"italic")
  show heading.where(level:3):set text(size:12pt,style:"italic",weight:"regular")
  show heading.where(level:4):set text(size:12pt,style:"italic",weight:"regular")
  show figure.where(kind:image):set figure(supplement:[#F])
  show figure.where(kind:table):set figure(supplement:[#TB])
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:8.7pt)
  show figure.caption:set block(width:100%,sticky:true,above:5pt,below:5pt)
  show figure.caption:set align(left)
  set table(align:left+top)
  show table:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  set math.equation(numbering:"(1)")
  let field(n,b)=if has(b){heading(level:1,numbering:none,n);b}
  let appword=T("Appendix","Appendix")
  let app-heading(..nums)=if nums.pos().len()==1{[#appword #numbering("A",nums.pos().first()):]}else{numbering("A.1",..nums.pos())}
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==heading and e.numbering==app-heading{
      link(it.target,[#appword #numbering("A.1",..counter(heading).at(e.location()).slice(0,e.level))])
    }else{it}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:app-heading,supplement:[#appword])
    let nr(n)=[#numbering("A",counter(heading).get().first()).#n]
    show figure.where(kind:image):set figure(numbering:nr)
    show figure.where(kind:table):set figure(numbering:nr)
    set math.equation(numbering:n=>[(#nr(n))])
    show heading.where(level:1,numbering:app-heading):it=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      it
    }
    s("appendix")
  }
  let bib-section(n)=if has(s("bibliography")) or has(slots.at("bib_manual",default:none)){
    heading(level:1,numbering:none,n)
    let manual=slots.at("bib_manual",default:none)
    if has(manual){manual}
    let languages=(pl:[Polish],ru:[Russian],uk:[Ukrainian],bg:[Bulgarian],cs:[Czech],sk:[Slovak],de:[German],fr:[French],es:[Spanish],pt:[Portuguese],it:[Italian],ro:[Romanian],hu:[Hungarian],zh:[Chinese],ja:[Japanese],ko:[Korean],hr:[Croatian],sr:[Serbian],el:[Greek],tr:[Turkish],ar:[Arabic])
    let entries=slots.at("bib_entries",default:()).sorted(key:e=>e.at("order",default:e.index))
    set text(size:12pt)
    oni-bib-default(mode:"hanging",entries:entries.map(e=>{
      let lang=languages.at(e.lang,default:none)
      if lang==none{e}else{e+(body:[#e.body (in #lang)])}
    }),leading:8.7pt,entry-spacing:8.7pt)
  }
  let authors()=if not meta.is_blind{
    set par(first-line-indent:0pt)
    for a in au{
      text(weight:"bold",a.name);parbreak()
      if has(a.at("affiliation",default:"")){a.at("affiliation",default:"");parbreak()}
      if has(a.at("orcid",default:"")){a.at("orcid",default:"");parbreak()}
      if has(a.at("email",default:"")){a.at("email",default:"");parbreak()}
    }
    s("author-note")
  }
  let abstract(n,b,kw)={
    if has(b){heading(level:1,numbering:none,n);block(sticky:has(kw),b)}
    if has(kw){parbreak();[#text(weight:"bold",T("Keywords","Keywords")): #kw]}
  }
  let part=g("export_part")
  show footnote.entry:e=>context{
    if part not in ("tables","figures") or not query(<aep-source-note>).any(m=>m.value==e.note.location()){e}
  }
  set footnote.entry(separator:[]) if part=="figures"
  let info()={
    align(center,text(size:14pt,weight:"bold",meta.title))
    authors()
    if meta.keywords_list.len()>0{parbreak();[*Keywords:* #meta.keywords_list.join(", ")]}
  }
  let capture(content,print-positions:true)={
    show figure:f=>context{
      if f.kind in (image,table){
        let p=oni-parts(f)
        let nr=if f.numbering==none{none}else{numbering(f.numbering,counter(figure.where(kind:f.kind)).at(f.location()).first())}
        let title=if p==none{if f.caption==none{[]}else{f.caption.body}}else{p.title}
        pdf.artifact([#metadata((kind:f.kind,body:if p==none{f.body}else{p.body},title:title,number:nr,note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated}))<aep-object>])
        if print-positions{block(above:8pt,below:8pt,[Insert #if f.kind==image{F}else{TB} #nr here.])}
      }else if print-positions{f}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,body:t,title:none,number:none,note:none,translated:none))<aep-object>#if print-positions{[Insert unnumbered table here.]}])
    content
  }
  let article-body()={
    field([Introduction],s("introduction"))
    s("body")
    field([Conclusions],s("conclusion"))
    if not meta.is_blind{
      field([Acknowledgements],s("acknowledgements"))
      field([Funding],s("funding"))
      field([Data availability],s("data-availability"))
    }
    field([Conflict of interest],s("competing-interests"))
    field([Ethics],s("ethics-statement"))
    appendix()
    s("figures");s("tables")
  }
  let collect-only()={
    show text:_=>none
    show heading:_=>none
    show math.equation:_=>none
    show ref:_=>none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<aep-source-note>])}
    pdf.artifact(capture(article-body(),print-positions:false))
  }
  let objects(kind)=context{
    let entries=query(<aep-object>).map(x=>x.value).filter(x=>x.kind==kind)
    for (i,p) in entries.enumerate(){
      if i>0{pagebreak(weak:true)}
      let title=if p.number==none{p.title}else{[#if kind==image{F}else{TB} #p.number. #p.title]}
      set figure.caption(position:if kind==table{top}else{bottom})
      show figure.where(kind:table):set block(breakable:true)
      figure(p.body,kind:kind,caption:title,numbering:none,supplement:[],outlined:false)
      if p.translated!=none{p.translated}
      if p.note!=none{p.note}
    }
  }
  if part=="info"{info();field([Abstract],s("abstract"))}
  else if part in ("tables","figures"){
    collect-only()
    objects(if part=="tables"{table}else{image})
    if part=="figures"{s("figure-legends")}
  }else{
    if part=="complete"{info()}
    if has(s("abstract")){field([Abstract],s("abstract"))}
    if part=="text"{capture(article-body())}else{article-body()}
    if part=="text" and has(s("figure-legends")){[Figure legends are included in the Figures export.]}
    else if has(s("figure-legends")){parbreak();s("figure-legends")}
    bib-section([References])
  }
}

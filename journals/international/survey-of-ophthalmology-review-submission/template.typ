#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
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
  set heading(numbering:(..ns)=>{let n=ns.pos();numbering(("I.","A.","1.","a.").at(calc.min(n.len(),4) - 1),n.last())})
  show heading:set text(size:size,weight:"bold")
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(weight:"bold",style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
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
  show footnote.entry:f=>context{if not query(<survoph-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<survoph-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let symbols=("*","†","‡","§","||","¶")
  let symbol(n)=symbols.at(calc.rem(n - 1,symbols.len())) * (calc.floor((n - 1)/symbols.len())+1)
  let table-body(body)=context{
    let start=here()
    counter("survoph-table-note").update(0)
    {
      show footnote:f=>{
        counter("survoph-table-note").step()
        context{
          let mark=symbol(counter("survoph-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<survoph-table-note>]
        }
      }
      body
    }
    context for m in query(selector(<survoph-table-note>).after(start).before(here())){
      block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
    }
  }
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:size,weight:"bold",meta.title))}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let affs=au.map(units).flatten().dedup()
  let identity()=if named and au.len()>0{
    block(width:100%,below:6pt,sticky:true,au.map(a=>[#a.name#if has(a.at("degree",default:"")){[, #a.degree]}#if units(a).len()>0{super(units(a).map(u=>numbering("a",affs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}#if has(a.at("present_address",default:"")){footnote(numbering:"1",[Present address of #a.name: #a.present_address])}]).join(", "))
    for (i,u) in affs.enumerate(){block([#super(numbering("a",i+1)) #u])}
    let equal=au.filter(a=>a.at("equal_contribution",default:false))
    if equal.len()>0{block([#equal.map(a=>a.name).join(", ",last:" and ") contributed equally to this work.])}
    for a in au{
      for (label,v) in (([Email],a.at("email",default:"")),([ORCID],a.at("orcid",default:"")),([Address],a.at("address",default:"")),([Author note],a.at("note",default:""))){
        if has(v){block([#a.name, #label: #v])}
      }
    }
  }
  let sec(label,k)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let field(label,k)=if has(g(k)){block([#strong(label): #g(k)])}
  let safe(k)=if named{k}else{k+"-blind"}
  let titlepage()={
    title();identity()
    if named{
      sec([Author degrees],"author-degrees")
      field([Address for mailing proofs],"correspondence_address")
      field([Correspondence telephone],"correspondence_phone")
    }
  }
  let selected=g("key_references").split("\n").filter(x=>x!="").map(line=>{
    let parts=line.split(regex("\\s*\\|\\s*"))
    (key:parts.first(),note:parts.slice(1).join("|"))
  })
  let entries=s("bib_entries")
  let key-passage()=if selected.len()>0 or has(s("key-references")){
    heading(numbering:none,[Key References])
    for a in selected{
      let e=entries.find(e=>e.key==a.key)
      if e==none{block([#a.key#if a.note!=""{[: #a.note]}])}
      else{
        let mark=super(str(e.index))
        block([#if e.target!=none{link(label(e.target),mark)}else{mark} #a.note])
      }
    }
    if has(s("key-references")){s("key-references")}
  }
  let refs()=if has(s("bib_manual")) or entries.len()>0{
    heading(numbering:none,[References])
    if has(s("bib_manual")){s("bib_manual")}
    if entries.len()>0{
      set text(size:size)
      oni-bib-default(mode:"grid",leading:lead,entry-spacing:lead,entries:entries.map(e=>{
        if selected.any(a=>a.key==e.key){(..e,label:strong(e.label),body:strong(e.body))}else{e}
      }))
    }
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context{
      counter(math.equation).update(0)
      block(width:100%,sticky:true,[Appendix #counter(heading).display("A"). #h.body])
    }
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    set figure(numbering:n=>context numbering("A.1",counter(heading).get().first(),n))
    s("appendix")
  }
  let capture(content,visible:true)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes}))<survoph-art>])
      if visible{block(width:100%,align(center,[#if f.kind==table{[Table #n at end of manuscript]}else{[Figure #n supplied separately]}]))}
    }
    show table:tab=>{
      pdf.artifact([#metadata((kind:table,n:none,body:tab,title:none,note:none,translated:none,footnotes:none))<survoph-art>])
      if visible{block(width:100%,align(center,[Table at end of manuscript]))}
    }
    content
  }
  let replay(kind,images:false,captions:true)=context{
    let items=query(<survoph-art>).map(m=>m.value).filter(x=>x.kind==kind)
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
  if mode=="highlights"{title();sec([Highlights],"highlights");return}
  if mode=="supplement"{title();identity();sec([Supplementary material],"supplement");return}
  if mode=="figures"{
    set par.line(numbering:none)
    set heading(bookmarked:false,outlined:false)
    set footnote.entry(separator:none)
    {
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<survoph-hidden-note>])}
      pdf.artifact(capture({body();s("figures");s("tables");appendix()},visible:false))
    }
    replay(image,images:true,captions:false);return
  }
  titlepage()
  sec([Abstract],"abstract")
  if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  capture({body();s("figures");s("tables")})
  sec([Method of literature search],"literature-search")
  key-passage()
  sec([Declaration of Generative AI and AI-assisted technologies in the writing process],safe("ai-declaration"))
  sec([Ethics],safe("ethics-statement"))
  sec([Data availability],safe("data-availability"))
  if named{sec([CRediT authorship contribution statement],"author-contributions")}
  if has(s(safe("competing-interests"))) or named and (has(s("funding")) or g("no_conflict",d:false)){
    heading(numbering:none,[Disclosure])
    if has(s(safe("competing-interests"))){s(safe("competing-interests"));parbreak()}
    else if named and g("no_conflict",d:false){[The authors report no proprietary or commercial interest in any product mentioned or concept discussed in this article.];parbreak()}
    if named and has(s("funding")){block([*Funding:* #s("funding")])}
  }
  if named{sec([Acknowledgments],"acknowledgements")}
  refs()
  if has(s("other-cited-material")){
    heading(numbering:none,[Other Cited Material])
    set enum(numbering:"A.")
    s("other-cited-material")
  }
  capture(appendix())
  context if query(<survoph-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){
    pagebreak(weak:true);heading(numbering:none,[Figure legends])
    replay(image,images:false)
    if has(s("figure-legends")){s("figure-legends")}
  }
  replay(table)
  if mode=="complete"{
    context if query(<survoph-art>).any(m=>m.value.kind==image){pagebreak(weak:true);replay(image,images:true,captions:false)}
    if has(s("highlights")){pagebreak(weak:true);sec([Highlights],"highlights")}
    if has(s("supplement")){pagebreak(weak:true);sec([Supplementary material],"supplement")}
  }else{
    if has(s("highlights")){block([Highlights are supplied separately.])}
    if has(s("supplement")){block([Supplementary material is supplied separately.])}
  }
}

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
  let lead=8.7pt
  set document(title:meta.title,author:au.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:size,top-edge:1em,bottom-edge:0pt,lang:"en",region:"US")
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set text(size:size,weight:"bold")
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set text(weight:"regular")
  show heading.where(level:3): h=>block(sticky:true,underline(h.body))
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  set table(stroke:(x:none,y:.45pt),align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show footnote.entry:f=>context{if not query(<jddg-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<jddg-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let symbol(n)=numbering("a",n)
  let table-body(body)=context{
    let start=here()
    counter("jddg-table-note").update(0)
    {
      show footnote:f=>{
        counter("jddg-table-note").step()
        context{
          let mark=symbol(counter("jddg-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<jddg-table-note>]
        }
      }
      body
    }
    context for m in query(selector(<jddg-table-note>).after(start).before(here())){
      block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
    }
  }
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:size,weight:"bold",meta.title))}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let affs=au.map(units).flatten().dedup()
  let identity()=if named and au.len()>0{
    let equal=au.filter(a=>a.at("equal_contribution",default:false))
    block(width:100%,below:6pt,sticky:true,au.map(a=>[#a.name#if has(a.at("degree",default:"")){[, #a.degree]}#if units(a).len()>0{super(units(a).map(u=>str(affs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}#if a.at("equal_contribution",default:false){super("†")}#if has(a.at("present_address",default:"")){footnote([Present address (#a.name): #a.present_address])}]).join(", "))
    for (i,u) in affs.enumerate(){block([#super(str(i+1)) #u])}
    if equal.len()>0{block([† #equal.map(a=>a.name).join(", ",last:" and ") contributed equally to this work.])}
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
    field([Article type],"article_type")
    field([Journal section],"journal_section")
    field([Running title],"short_title")
    if named{
      field([Correspondence address],"correspondence_address")
      field([Telephone],"correspondence_phone")
      field([Fax],"correspondence_fax")
      sec([Author contributions],"author-contributions")
    }
    sec([Ethical approval],safe("ethics-statement"))
    sec([Informed consent],safe("consent"))
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:6mm)}else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context{
      block(width:100%,sticky:true,[Appendix #counter(heading).display("A"). #h.body])
    }
    let parts=s("appendix").at("children",default:(s("appendix"),))
    let starts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).depth==1)
    let section(items,n)={
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      set figure(numbering:j=>numbering("A.1",n,j))
      set math.equation(numbering:j=>[(#numbering("A.1",n,j))])
      items.join()
    }
    if starts.len()==0{section(parts,1)}
    else{
      if starts.first()>0{section(parts.slice(0,starts.first()),1)}
      for (i,k) in starts.enumerate(){
        section(parts.slice(k,starts.at(i+1,default:parts.len())),i+1)
      }
    }
  }
  let capture(content,visible:true)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes}))<jddg-art>])
      if visible{block(width:100%,align(center,[#if f.kind==table{[Table #n at end of manuscript]}else{[Figure #n supplied separately]}]))}
    }
    show table:tab=>{
      pdf.artifact([#metadata((kind:table,n:none,body:tab,title:none,note:none,translated:none,footnotes:none))<jddg-art>])
      if visible{block(width:100%,align(center,[Table at end of manuscript]))}
    }
    if not visible{
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jddg-hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let replay(kind,images:false,captions:true)=context{
    let items=query(<jddg-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      let cap=if has(x.title){block(width:100%,above:lead,below:lead,sticky:true,[#strong[#if kind==table{[Table]}else{[Figure]} #x.n.] #x.title])}
      if kind==table{cap;table-body(x.body)}
      else{if images{if mode=="figures" and i>0{pagebreak(weak:true)};block(sticky:true,align(center,x.body))};if captions{cap}}
      if captions and has(x.note){x.note;parbreak()}
      if captions and has(x.translated){x.translated}
      if captions and has(x.footnotes){x.footnotes}
    }
  }

  let body()={s("body");field([Trial registration],"trial_registration")}
  let hide-support()={
    show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect).or(figure).or(table):none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<jddg-hidden-note>])}
    set heading(bookmarked:false,outlined:false)
    pdf.artifact(appendix())
  }
  let abs()={
    let pairs=(([Background and objectives],"abstract-background"),([Patients and methods],"abstract-methods"),([Results],"abstract-results"),([Conclusions],"abstract-conclusions"))
    if has(s("abstract")) or pairs.any(p=>has(s(p.last()))){
      heading(numbering:none,[Abstract])
      if has(s("abstract")){s("abstract");parbreak()}
      for (label,k) in pairs{if has(s(k)){block([#strong(label): #s(k)])}}
    }
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  }
  if mode=="cover-letter"{
    if named{title();identity();field([Journal section],"journal_section");sec([Cover letter],"cover-letter")}
    return
  }
  if mode=="appendix"{title();identity();appendix();return}
  if mode=="supplement"{title();identity();sec([Supporting information],"supplement");return}
  if mode in ("figures","tables"){
    set heading(bookmarked:false,outlined:false)
    show footnote.entry:none
    set footnote.entry(separator:none)
    capture({body();s("figures");s("tables")},visible:false)
    if mode=="figures"{replay(image,images:true,captions:false)}else{replay(table)}
    return
  }
  titlepage()
  let has-abs=("abstract","abstract-background","abstract-methods","abstract-results","abstract-conclusions").any(k=>has(s(k))) or meta.keywords_list.len()>0
  if has-abs{pagebreak(weak:true);abs()}
  if has(s("body")){pagebreak(weak:true)}
  capture({body();s("figures");s("tables")})
  sec([Data availability statement],safe("data-availability"))
  sec([Declaration of AI use],safe("ai-declaration"))
  field([Use of AI translation tools],if named{"ai_translation"}else{"ai_translation_blind"})
  field([Terminology accuracy checked by the authors],if named{"terminology_checked"}else{"terminology_checked_blind"})
  sec([Conflict of interest],safe("competing-interests"))
  if not has(s(safe("competing-interests"))) and named and g("no_conflict",d:false){block([*Conflict of interest:* None declared.])}
  if named{sec([Funding],"funding");sec([Acknowledgments],"acknowledgements")}
  if mode!="complete" and has(s("appendix")){hide-support();block([Appendices are supplied separately.])}
  refs()
  context if query(<jddg-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){
    pagebreak(weak:true);heading(numbering:none,[Figure legends]);replay(image,images:false)
    if has(s("figure-legends")){s("figure-legends")}
  }
  context if query(<jddg-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
  if mode=="complete"{
    context if query(<jddg-art>).any(m=>m.value.kind==image){pagebreak(weak:true);replay(image,images:true,captions:false)}
    if has(s("appendix")){pagebreak(weak:true);appendix()}
    if has(s("supplement")){pagebreak(weak:true);sec([Supporting information],"supplement")}
    if named and has(s("cover-letter")){pagebreak(weak:true);sec([Cover letter],"cover-letter")}
  }else{
    if has(s("supplement")){block([Supporting information is supplied separately.])}
    if named and has(s("cover-letter")){block([Cover letter is supplied separately.])}
  }
}

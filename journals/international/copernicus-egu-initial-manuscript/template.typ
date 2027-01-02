#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let get(k)=meta.at(k,default:"")
  let part=meta.at("document_part",default:"main")
  let jbji=get("journal_profile")=="jbji"
  let aab=get("journal_profile")=="aab"
  let jm=get("journal_profile")=="jm"
  let npg=get("journal_profile")=="npg"
  let wcd=get("journal_profile")=="wcd"
  let three-line=jm or get("journal_profile") in ("geochronology","ejm")
  let letter-notes=jbji or npg or wcd or aab
  show footnote.entry:f=>context {
    if not letter-notes or not query(<jbji-table-note>).any(m=>m.value.loc==f.note.location()){f}
  }
  let slot(k)=slots.at(k,default:none)
  let has(k)=slot(k) not in (none,[],[ ])
  let authors=if meta.is_blind{()}else{meta.authors}
  let membership(a)=a.at("affiliation_list",default:()).map(u=>{let en=u.at("name_en",default:"");if en!=""{en}else{u.at("name",default:"")}}).filter(x=>x!="").dedup()
  let units=authors.map(membership).flatten().dedup()
  let primary=authors.find(a=>a.name==get("corresponding_author"))
  if primary==none{primary=authors.find(a=>a.at("email",default:"")!="")}
  let dec=get("deceased_authors").split(", ")
  let eq=get("equal_authors").split(", ")
  let names=authors.map(a=>{
    let n=membership(a).map(u=>str(units.position(x=>x==u)+1)).join(",")
    [#a.name#super(n+if a.name in dec{"†"}else{""}+if a.name in eq{"*"}else{""})]
  })
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:595.35pt,height:680.4pt,margin:(left:46.8pt,right:46.8pt,top:28.35pt,bottom:66.9pt),
    header:none,footer-descent:17pt,numbering:none,footer:context align(center,text(font:latin-serif,size:12pt,str(counter(page).get().first()))))
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:true,leading:8.7pt,spacing:8.7pt)
  set par.line(numbering:if (jbji or three-line or npg or wcd) and not meta.at("jbji_line_numbers",default:true){none}else{n=>if calc.rem(n,5)==0{text(font:latin-serif,size:8pt,str(n))}else{[]}},
    number-margin:left,number-clearance:11.35pt,number-align:right,numbering-scope:"document")
  let head-text(body,sz,lead,before,after,bold:false)=block(width:100%,above:before,below:after,{
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    text(body,size:sz,weight:if bold{"bold"}else{"regular"})
  })
  let supplement()={
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"S1.1")
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    show figure.where(kind:table):set figure.caption(position:top)
    if has("supplementary"){slot("supplementary")}
    if has("supporting-information"){if has("supplementary"){parbreak()};slot("supporting-information")}
  }
  if part=="supplement"{supplement();return}
  if part=="short-summary"{if has("short-summary"){slot("short-summary")};return}
  head-text(meta.title,17pt,5pt,18pt,0pt,bold:true)
  if names.len()>0{
    head-text(names.join([, ]),12pt,2pt,9pt,0pt)
    if units.len()>0{
      let address=units.enumerate().map(((i,u))=>[#super(str(i+1))#u]).join(linebreak())
      head-text(address,12pt,2pt,6pt,0pt)
    }
    if authors.any(a=>a.name in dec){head-text([#super("†")Deceased.],12pt,2pt,6pt,0pt)}
    if authors.any(a=>a.name in eq){head-text([#super("*")These authors contributed equally to this work.],12pt,2pt,6pt,0pt)}
    if primary!=none and primary.at("email",default:"")!=""{
      head-text([Correspondence to: #primary.name (#link("mailto:"+primary.email,primary.email))],12pt,2pt,6pt,18pt)
    }
  }
  if "abstract" in slots{block(width:100%,[ *Abstract.* #slots.abstract])}
  if has("abstract-de"){block(width:100%,{set text(lang:"de");[*Kurzfassung.* #slot("abstract-de")]})}
  if "graphical-abstract" in slots{
    show figure:set figure(numbering:none,outlined:false)
    block(width:100%,slots.at("graphical-abstract"))
  }
  set heading(numbering:"1.1")
  show heading:set block(above:12pt,below:12pt,sticky:true)
  show heading.where(level:1):set block(above:24pt)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:4):it=>block(width:100%,sticky:true,text(it.body,size:11pt,style:"italic",weight:"regular"))
  show heading.where(level:5).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:11pt,style:"italic",weight:"regular")
  set figure.caption(separator:[: ])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(leading:2pt,spacing:2pt)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  set table(stroke:if three-line {(_, y)=>if y==0{(top:.75pt,bottom:.45pt)}} else {.45pt},inset:3pt)
  show table:set text(size:10pt)
  show table:set par(leading:2pt,spacing:2pt)
  show footnote.entry:set par.line(numbering:none)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:2pt,spacing:2pt)
  set math.equation(numbering:"(1)",number-align:right)
  show math.equation.where(block:true):set align(left)
  let letter-table(body)=context {
    let start=here()
    counter("jbji-table-note").update(0)
    {
      show footnote:f=>{
        counter("jbji-table-note").step()
        context {
          let mark=numbering("a",counter("jbji-table-note").get().first())
          [#super(mark)#metadata((loc:f.location(),mark:mark,body:f.body))<jbji-table-note>]
        }
      }
      body
    }
    context {
      for m in query(selector(<jbji-table-note>).after(start).before(here())) {
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  show: if letter-notes{oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(4pt,weak:true)}
      letter-table(p.body)
      if not p.above{v(4pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })}else{it=>it}
  slots.body
  if "appendix" in slots{
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:(..levels)=>{
      let n=levels.pos()
      if n.len()==1{"Appendix "+numbering("A",n.first())}else{numbering("A.1",..n)}
    })
    let a(n)=numbering("A",calc.max(1,counter(heading).get().at(0,default:1)))+str(n)
    set figure(numbering:a)
    set math.equation(numbering:n=>[(#a(n))])
    show heading.where(level:1):it=>{
      let vnum=context counter(heading).display(it.numbering)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      block(width:100%,sticky:true,[#vnum#if it.body!=[]{[: #it.body]}])
    }
    slots.appendix
  }
  let note(title,b)={heading(numbering:none,title);b}
  for (title,key) in (([Code availability],"code_availability"),
      ([Data availability],if meta.is_blind{"anonymous_data_availability"}else{"data_availability"}),
      ([Interactive computing environment],"interactive_computing"),([Sample availability],"sample_availability"),
      ([Video supplement],"video_supplement"),([Team list],"team_members"),
      ([Author contribution],if meta.is_blind{"anonymous_contribution"}else{"author_contribution"}),
      ([Competing interests],if meta.is_blind{"anonymous_disclosures"}else{"disclosures"})){
    let body=if jm and meta.is_blind and key=="team_members"{""}else{get(key)}
    let conflict=key in ("anonymous_disclosures","disclosures")
    let required=conflict or key in ("anonymous_data_availability","data_availability","anonymous_contribution","author_contribution")
    if conflict and body=="" and (not npg or not meta.is_blind) and meta.at("no_competing_interests",default:false){
      note(title,[The authors declare that they have no conflict of interest.])
    }else if required or body!=""{note(title,body)}
  }
  for (title,key) in (([Statement on inclusion in global research],if meta.is_blind{"inclusion-statement-blind"}else{"inclusion-statement"}),
      ([Ethical statement],if meta.is_blind{"ethics-blind"}else{"ethics"}),
      ([Disclaimer],if meta.is_blind{"disclaimer-blind"}else{"disclaimer"})){
    let body=slots.at(key,default:none)
    if (key in ("ethics","ethics-blind") and (jbji or aab or meta.at("require_ethical_statement",default:false))) or (body!=none and body!=[]){note(title,body)}
  }
  if not meta.is_blind and ("acknowledgements" in slots or get("funding")!=""){
    note([Acknowledgements],{
      if "acknowledgements" in slots{slots.acknowledgements}
      if get("funding")!=""{parbreak();get("funding")}
    })
  }
  if slots.bibliography!=none and slots.bibliography!=[]{
    heading(numbering:none)[References]
    render-bib(slots.bibliography,size:12pt,leading:8.7pt,entry-spacing:8.7pt)
  }
  let has-supp=has("supplementary") or has("supporting-information")
  if part=="preview"{
    if has-supp{pagebreak(weak:true);supplement()}
    if has("short-summary"){pagebreak(weak:true);heading(numbering:none)[Short summary];slot("short-summary")}
  }else{
    if has-supp{block(width:100%,above:6pt,text(style:"italic",[Supplementary material is supplied separately.]))}
    if has("short-summary"){block(width:100%,above:6pt,text(style:"italic",[Short summary is supplied separately.]))}
  }
}

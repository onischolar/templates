#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x)=x not in (none,"",[],(),[ ])
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(if meta.is_blind and k in ("competing-interests","data-availability","ai-declaration"){k+"-blind"}else{k},default:[])
  let a=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"a4",margin:(x:17mm,y:25.4mm),numbering:"1",number-align:center)
  set text(font:latin-serif,size:12pt,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:1.8pt,spacing:6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular")
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true):set block(above:12pt,below:12pt)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:1.8pt,spacing:6pt,justify:false)
  show figure.caption.where(position:top):set block(sticky:true)
  show table:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set table(inset:(x:4pt,y:4pt))
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:13pt,first-line-indent:0pt)
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()){f}}
  let table-body(body)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=numbering("a",counter("export-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body)
      if not p.above{v(6pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  let sec(k,label)=if has(s(k)){heading(numbering:none,outlined:false,label);s(k)}
  let units(x)=x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs=a.map(units).flatten().dedup(key:u=>u.name)
  let marks(x)=units(x).map(u=>numbering("a",orgs.position(v=>v.name==u.name)+1)).join(",")
  let front()={
    if has(meta.title){align(center,block(width:100%,below:10pt,text(size:14pt,weight:"bold",meta.title)))}
    if a.len()>0{
      align(center,a.map(x=>[#x.name#if has(marks(x)){super(emph(marks(x)))}#if x.at("corresponding",default:false){super("*")}]).join(", "))
      for(i,u)in orgs.enumerate(){block(width:100%,[#super(emph(numbering("a",i+1))) #u.name])}
      for x in a{
        let parts=(x.at("address",default:""),x.at("email",default:""),x.at("phone",default:""),x.at("fax",default:"")).filter(has)
        if parts.len()>0 or x.at("corresponding",default:false){block(width:100%,[#x.name#if x.at("corresponding",default:false){[ (Corresponding author)]}: #parts.join("; ")])}
        if has(x.at("present_address",default:"")){block(width:100%,[#x.name — Present address: #x.present_address])}
        if has(x.at("note",default:"")){block(width:100%,[#x.name: #x.note])}
        if g("include_orcid",d:false) and has(x.at("orcid",default:"")){block(width:100%,[#x.name: #x.orcid])}
      }
    }
    if not meta.is_blind{
      if has(g("contact_phone")){block(width:100%,[Telephone: #g("contact_phone")])}
      if has(g("contact_fax")){block(width:100%,[Fax: #g("contact_fax")])}
      if has(s("contact-details")){s("contact-details")}
    }
  }
  let appendix()={
    if has(s("appendix")){
      let ap=s("appendix")
      let pieces=if ap.has("children"){ap.children}else{(ap,)}
      let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
      for i in range(calc.max(1,starts.len())){
        let letter=numbering("A",i+1)
        let start=if i==0{0}else{starts.at(i)}
        let stop=starts.at(i+1,default:pieces.len())
        counter(heading).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
        {
          set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
          show heading.where(level:1):h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
          show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
          show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
          set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
          if starts.len()==0{heading(level:1,[Appendix])}
          pieces.slice(start,stop).join()
        }
      }
    }
  }
  let bib()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:1.5pt,entry-spacing:3pt,hanging-indent:20pt)}
    else{s("bib_manual")}
  }
  let part=g("document_part",d:"main")
  if part=="cover-letter"{
    if not meta.is_blind{front();sec("cover-letter",[Cover letter]);sec("novelty",[Scope and novelty])}
    return
  }
  if part=="graphical-abstract"{
    set page(width:176mm,height:60mm,margin:0pt,numbering:none)
    show figure:f=>f.body
    s("graphical-abstract")
    return
  }
  if part=="supplement"{
    sec("supplementary",[Supplementary material])
    bib()
    return
  }
  front()
  sec("abstract",[Comprehensive Summary])
  if has(s("summary-image")){
    show figure:set figure(numbering:none,outlined:false)
    align(center,s("summary-image"))
  }
  if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
  sec("background-originality",[Background and Originality])
  sec("notation",[Nomenclature])
  s("body")
  sec("tables",[Tables])
  sec("figures",[Figures])
  appendix()
  if not meta.is_blind{
    sec("acknowledgements",[Acknowledgements])
    sec("funding",[Funding])
    sec("author-contributions",[Author contributions])
  }
  sec("competing-interests",[Conflict of Interest])
  sec("data-availability",[Data availability])
  sec("ai-declaration",[Declaration of generative AI and AI-assisted technologies])
  bib()
  if has(s("figure-legends")){sec("figure-legends",[Figure captions])}
  if part=="preview"{
    if has(s("graphical-abstract")){pagebreak(weak:true);sec("graphical-abstract",[Graphical Abstract])}
    if has(s("supplementary")){pagebreak(weak:true);sec("supplementary",[Supplementary material])}
    if not meta.is_blind and (has(s("cover-letter")) or has(s("novelty"))){pagebreak(weak:true);sec("cover-letter",[Cover letter]);sec("novelty",[Scope and novelty])}
  }else{
    if has(s("graphical-abstract")){block(width:100%,[The graphical abstract is supplied on a separate sheet.])}
    if has(s("supplementary")){block(width:100%,[Supplementary material is supplied separately.])}
    if not meta.is_blind and (has(s("cover-letter")) or has(s("novelty"))){block(width:100%,[The cover letter is supplied separately.])}
  }
}

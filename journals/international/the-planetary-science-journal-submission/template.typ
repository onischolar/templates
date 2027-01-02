#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let has(x)=x not in (none,"",[],(),[ ])
  let s(k)=slots.at(k,default:[])
  let g(k,d:"")=meta.at(k,default:d)
  let authors=if meta.is_blind{()}else{meta.authors}
  let part=g("document_part",d:"main")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",header:context{
    set par.line(numbering:none)
    if has(g("short_title")){align(center,g("short_title"))}
  })
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:6pt,spacing:6pt,first-line-indent:(amount:18pt,all:true),justify:false)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:9pt) if part in ("main","complete")
  show heading:set par(first-line-indent:0pt)
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:18pt,below:10pt,sticky:true)
  show heading.where(level:1):h=>context{
    block(width:100%,above:18pt,below:10pt,sticky:true,align(center,if h.numbering==none{upper(h.body)}else{[#numbering(h.numbering,..counter(heading).at(h.location())) #upper(h.body)]}))
  }
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show figure:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set table(stroke:(x:none,y:.5pt),inset:(x:4pt,y:4pt),align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let local-table(body)=context{
    let start=here()
    counter("psj-table-note").update(0)
    {
      show footnote:f=>{
        counter("psj-table-note").step()
        context{
          let mark=numbering("a",counter("psj-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<psj-table-note>]
        }
      }
      body
    }
    context for m in query(selector(<psj-table-note>).after(start).before(here())){
      block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
    }
  }
  show footnote.entry:f=>context{if not query(<psj-table-note>).any(m=>m.value.loc==f.note.location()){f}}
  show:oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      local-table(p.body)
      if not p.above{v(6pt,weak:true);p.captions}
      if p.note!=none{block(above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  let sec(k,title)=if has(s(k)){
    heading(outlined:false,numbering:none,title)
    s(k)
  }
  let contact()={
    let aff(a)=a.affiliation_list.map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
    let units=authors.map(aff).flatten().dedup()
    if authors.len()>0{
      block(width:100%,align(center,authors.map(a=>[#a.name#if aff(a).len()>0{super(aff(a).map(u=>str(units.position(v=>v==u)+1)).join(","))}#if has(a.at("note",default:"")){footnote(a.note)}#if has(a.at("present_address",default:"")){footnote(a.present_address)}]).join(", ")))
      if has(g("collaboration")){block(width:100%,align(center,g("collaboration")))}
      for (i,u) in units.enumerate(){block(width:100%,align(center,[#super(str(i+1)) #u]))}
      for a in authors{
        if has(a.at("email",default:"")) or has(a.at("orcid",default:"")){
          block(width:100%,[#a.name#if has(a.at("email",default:"")){[, #a.email]}#if has(a.at("orcid",default:"")){[, ORCID: #a.orcid]}])
        }
      }
    }
    s("contact-details")
  }
  let title=block(width:100%,below:12pt,align(center,[#strong(meta.title)#if not meta.is_blind and has(g("title_note")){footnote(g("title_note"))}]))
  if part=="cover-letter"{
    if not meta.is_blind{
      title
      contact()
      sec("acknowledgements",[Acknowledgments])
      sec("funding",[Funding])
      s("cover-letter")
    }
    return
  }
  if part=="title-page"{
    title
    if not meta.is_blind{contact()}
    return
  }
  if part=="supplement"{
    sec("supplementary",[Supporting information])
    return
  }
  title
  if not meta.is_blind{contact()}
  sec("abstract",[Abstract])
  if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
  s("body")
  sec("tables",[Tables])
  sec("figures",[Figures])
  if not meta.is_blind{
    sec("acknowledgements",[Acknowledgments])
    sec("funding",[Funding])
    sec("author-contributions",[Author Contributions])
  }
  sec("facilities",[Facilities])
  sec("software",[Software])
  if has(s("appendix")){
    let ap=s("appendix")
    let nodes=ap.at("children",default:(ap,))
    let starts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,starts.len())){
      let letter=numbering("A",i+1)
      counter(heading).update(0)
      counter(math.equation).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:18pt,below:10pt,sticky:true,align(center,strong([Appendix #letter. #upper(h.body)])))
        show figure.where(kind:table):set figure(numbering:n=>numbering("A1",i+1,n))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A1",i+1,n))])
        if starts.len()==0{heading(level:1)[Appendix]}
        nodes.slice(if i==0{0}else{starts.at(i)},starts.at(i+1,default:nodes.len())).join()
      }
    }
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(outlined:false,numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:6pt,entry-spacing:6pt)}
    else{s("bib_manual")}
  }
  if has(s("supplementary")){
    if part=="complete"{sec("supplementary",[Supporting information])}
    else{[Supporting information is supplied separately.];parbreak()}
  }
  if not meta.is_blind and part=="complete"{sec("cover-letter",[Cover letter])}
}

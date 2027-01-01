#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,[],[ ],"",())
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let a=if named{meta.authors}else{()}
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"a4",margin:(top:1in,bottom:1in,left:1.25in,right:1.25in),numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>emph([#h.body. ])
  set math.equation(numbering:"(1)")
  set figure(gap:7pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  show table:set text(size:10pt)
  show table.cell:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:4pt,spacing:4pt)
  let section(t,k)=if has(s(k)){heading(numbering:none,t);s(k);parbreak()}
  let safe(k)=if named{k}else{k+"-blind"}
  let print-title()=if has(meta.title){block(width:100%,below:10pt,sticky:true,text(size:14pt,weight:"bold",meta.title))}
  let authors()={
    let selected=a.filter(x=>x.at("corresponding",default:false))
    let fallback=a.find(x=>has(x.at("email",default:"")))
    for x in a{
      block(width:100%,sticky:true,strong(x.name))
      let aff=x.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      if aff.len()>0{block(width:100%,aff.join("; "))}
      if x in selected or (selected.len()==0 and x==fallback){block([Corresponding author])}
      for (lab,k) in (("Email","email"),("Address","address"),("Telephone","phone"),("ORCID","orcid"),("Present address","present_address"),("Author note","note")){
        if has(x.at(k,default:"")){block([#lab: #x.at(k)])}
      }
    }
    section([Author biographies],"author-biographies")
    section([Author note],"author-note")
  }
  let refs()={
    if has(s("bibliography")){
      heading(numbering:none)[References]
      render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)
    }
  }
  let appendix()={
    if has(s("appendix")){
      let ap=s("appendix")
      let pp=ap.at("children",default:(ap,))
      let starts=range(pp.len()).filter(i=>pp.at(i).func()==heading and pp.at(i).at("depth",default:1)==1)
      pagebreak(weak:true)
      for i in range(calc.max(1,starts.len())){
        let letter=numbering("A",i+1)
        let start=if i==0{0}else{starts.at(i)}
        let stop=starts.at(i+1,default:pp.len())
        counter(heading).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
        {
          set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
          show heading.where(level:1):h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
          set figure(numbering:n=>letter+str(n))
          set math.equation(numbering:n=>"("+letter+str(n)+")")
          if starts.len()==0{heading(level:1,[Appendix])}
          pp.slice(start,stop).join()
        }
      }
    }
  }
  let cover()={
    print-title()
    if named{
      for x in a{block(width:100%,x.name)}
      section([Cover letter],"cover-letter")
    }
  }
  if mode=="cover-letter"{cover();return}
  if mode=="supplement"{print-title();authors();section([Supplementary material],"supplement");refs();return}
  if mode in ("figures","tables"){
    let collect(b)={
      show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context{
        let p=oni-parts(f)
        if p!=none{pdf.artifact([#metadata((kind:f.kind,tag:if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))},label:f.supplement,title:p.title,body:p.body,note:p.note,translated:p.translated,footnotes:p.footnotes))<jmm-art>])}
      }
      show table:t=>pdf.artifact([#metadata((kind:table,tag:none,label:[Table],title:none,body:t,note:none,translated:none,footnotes:[]))<jmm-art>])
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jmm-hidden-note>])}
      pdf.artifact(b)
    }
    show footnote.entry:f=>context{if not query(<jmm-hidden-note>).any(m=>m.value==f.note.location()){f}}
    collect(s("body"));collect(s("tables"));collect(s("figures"));collect(appendix())
    context{
      let kind=if mode=="figures"{image}else{table}
      for (i,x) in query(<jmm-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
        if i>0{pagebreak(weak:true)}
        let cap=if x.tag!=none or x.title!=none{block(width:100%,below:6pt,[#strong([#x.label #x.tag.]) #x.title])}
        if kind==table{cap}
        x.body
        if kind==image{cap}
        if x.translated!=none{x.translated}
        if x.note!=none{x.note}
        x.footnotes
      }
    }
    return
  }
  print-title()
  if named{
    authors()
    if has(g("running_title")){block([Running title: #g("running_title")])}
    pagebreak(weak:true)
    print-title()
  }
  {
    set par(leading:8.7pt,spacing:8.7pt)
    section([Abstract],"abstract")
    if has(s("summary-contribution")) or has(s("body")){heading(numbering:none)[Summary Statement of Contribution];s("summary-contribution");parbreak()}
    if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join("; ")])}
  }
  let flow(b)={
    if g("art_layout")=="nearby-pages"{
      show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>{pagebreak(weak:true);f;pagebreak(weak:true)}
      b
    }else{b}
  }
  {
    set par.line(numbering:if g("line_numbers",d:false){"1"}else{none})
    flow(oni-run-in-headings(s("body"),levels:(4,5)))
    flow(s("tables"))
    flow(s("figures"))
  }
  if named{section([Acknowledgments],"acknowledgements")}
  section([Funding],safe("funding"))
  section([Disclosure statement],safe("conflicts"))
  section([Ethics approval],safe("ethics"))
  section([Data availability],safe("data-availability"))
  section([Author contributions],safe("author-contributions"))
  section([AI disclosure],safe("ai-declaration"))
  refs()
  flow(appendix())
  if mode=="complete"{
    section([Supplementary material],"supplement")
    if has(s("cover-letter")) and named{pagebreak(weak:true);cover()}
  }
}

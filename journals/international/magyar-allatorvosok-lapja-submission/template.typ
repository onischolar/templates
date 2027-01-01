#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(x)=x not in (none,"",[],[ ],())
  let out=m("output",default:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let priv(k)=s(if named{k}else{k+"-blind"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  let lead=8.7pt
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:"hu",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:true)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show ref:r=>context{
    let el=r.element
    if el!=none and el.func()==figure {
      let first=query(ref).find(x=>x.target==r.target)
      if first!=none and first.location()==r.location(){strong([(#r)])}else{r}
    }else{r}
  }
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%)
  show table:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  let field(l,v,level:1)=if has(v){heading(numbering:none,level:level,l);v;parbreak()}
  let pair(l,v)=if has(v){[*#l:* #v];parbreak()}
  let title()={
    block(width:100%,sticky:true,text(weight:"bold",meta.title))
    if has(m("title_en")){block(width:100%,sticky:true,text(lang:"en",weight:"bold",m("title_en")))}
    if named{
      block(width:100%,text(weight:"bold",style:"italic",authors.map(a=>a.name).join(", ")))
      for u in orgs{block(width:100%,u)}
      if authors.len()>0{pair([Első szerző e-mail címe],authors.first().at("email",default:""))}
      for a in authors{if has(a.at("present_address",default:"")){pair([Levelezési cím],a.present_address)}}
    }
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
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
  let separate-art(kind)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      pagebreak(weak:true)
      if kind==table{table-body(x.body)}else{align(center,x.body)}
      if x.n!=none or x.title!=none{block(width:100%,above:6pt,[*#x.n. #if kind==table{[TÁBLÁZAT.]}else{[ÁBRA.]}* #x.title])}
      if x.translated!=none{block(width:100%,text(lang:"en",[*#if kind==table{[TABLE]}else{[FIGURE]} #x.n.* #x.translated]))}
      if x.note!=none{block(x.note)}
      x.footnotes
    }
  }
  let capture(content,only:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      if p!=none{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
        if not only{
          block(width:100%,above:6pt,below:6pt,strong([(#n. #if f.kind==table{[táblázat]}else{[ábra]} a kézirat végén található.)]))
        }
      }
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art> #if not only{[A táblázat a kézirat végén található.]}])
    if only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[IRODALOMJEGYZÉK]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Melléklet])
    s("appendix")
  }
  let core()={s("body");s("tables");s("figures");appendix()}
  let abstracts()={
    field([ÖSSZEFOGLALÁS],s("abstract"))
    let parts=(([Background],s("abstract-en-background")),([Objectives],s("abstract-en-objectives")),([Materials and Methods],s("abstract-en-methods")),([Results and Discussion],s("abstract-en-results-discussion")))
    if has(s("abstract-en")) or parts.any(x=>has(x.last())){
      set text(lang:"en")
      heading(numbering:none)[SUMMARY]
      s("abstract-en");parbreak()
      for (l,v) in parts{if has(v){if m("article_type")=="review"{v;parbreak()}else{pair(l,v)}}}
    }
  }
  let supplement()=field([Mellékletek],s("supplement"))
  if out in ("tables","figures"){capture(core(),only:true);separate-art(if out=="tables"{table}else{image})}
  else if out=="supplement"{supplement();refs()}
  else{
    title()
    abstracts()
    capture(core())
    field([További ábramagyarázatok],s("figure-legends"))
    field([Etikai nyilatkozat],priv("ethics"))
    field([Összeférhetetlenség],priv("competing-interests"))
    field([Támogatás],priv("funding"))
    if named{field([KÖSZÖNETNYILVÁNÍTÁS],s("acknowledgements"))}
    if has(s("supplement")) and out!="complete"{[A kiegészítő anyagok külön fájlban találhatók.];parbreak()}
    refs()
    separate-art(table)
    separate-art(image)
    if out=="complete"{supplement()}
  }
}

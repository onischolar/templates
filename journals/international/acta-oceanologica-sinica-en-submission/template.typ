#import "/__oni__/bib.typ": oni-bib-default
#let manual-and-structured-bib(slots, mode:"grid",entries:(),hanging-indent:2em,leading:auto,entry-spacing:auto)={
  let manual = slots.at("bib_manual", default: none)
  {set par(first-line-indent:0pt);set par(hanging-indent:hanging-indent) if mode=="hanging";set par(leading:leading) if leading!=auto;set par(spacing:entry-spacing) if entry-spacing!=auto;manual}
  if entries.len()>0{oni-bib-default(mode:mode,entries:entries,hanging-indent:hanging-indent,leading:leading,entry-spacing:entry-spacing)}
}
#import "/__oni__/prelude.typ": latin-serif, oni-parts
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in ("",none,[],())
  let blind=get("is_blind")==true
  let authors=if blind{()}else{get("authors",d:())}
  let names=authors.map(a=>if has(a.at("name_en",default:"")){a.name_en}else{a.name})
  let unit(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let units=authors.map(unit).flatten().dedup(key:u=>u.name)
  let selected=authors.position(a=>a.at("corresponding",default:false))
  let correspond=if authors.len()==0{()}else{let i=if selected==none{0}else{selected};((i,authors.at(i)),)}
  let lead=15.6pt
  let band(s)=block(width:100%,above:10pt,below:5pt,sticky:true,strong(s))
  let href(em)=link("mailto:"+em,em.replace(regex("[@._/+:-]"),m=>m.text+str(sym.zws)))
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:31.75mm,header:none,footer:none)
  set text(font:latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"en")
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set footnote(numbering:"1")
  block(width:100%,below:8pt,sticky:true,text(size:12pt,weight:"bold",meta.title))
  if names.len()>0{
    let author-line=authors.enumerate().map(((i,a))=>{
      let idx=unit(a).map(u=>units.position(v=>u.name==v.name)+1).dedup()
      [#names.at(i)#if idx.len()>0{super(idx.map(str).join(","))}]
    }).join([, ])
    author-line
    parbreak()
    for (i,u) in units.enumerate(){
      [#super(str(i+1)) #if has(u.at("name_en",default:"")){u.name_en}else{u.name}]
      parbreak()
    }
    let tel=get("contact_telephone")
    for (i,a) in correspond{
      let em=a.at("email",default:"")
      if has(em) or has(tel){[#names.at(i)#if has(em){[, #href(em)]}#if has(tel){[, Tel.: #tel]}];parbreak()}
    }
  }
  let abs=slots.at("abstract",default:none)
  if has(abs){band("Abstract");abs;parbreak()}
  if get("keywords_list",d:()).len()>0{[#strong[Key words:] #get("keywords_list",d:()).join("; ")];parbreak()}
  set heading(numbering:"1.1")
  show heading:k=>block(width:100%,above:lead+(lead+12pt)/2,below:lead,sticky:true,strong([#if k.numbering!=none{counter(heading).display(k.numbering);h(.5em)}#k.body]))
  show ref:r=>context{let e=r.element;if e!=none and e.func()==heading and e.numbering==none{link(e.location(),e.body)}else{r}}
  set math.equation(numbering:"(1)",number-align:right)
  set figure(placement:none,gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.caption:c=>block(width:100%,[#if c.numbering!=none{[#strong[#c.supplement #c.counter.display(c.numbering).] ]}#c.body])
  set table(stroke:(x:none,y:.5pt),inset:(x:5pt,y:3pt))
  let target(k,n)=label("oni-aos-"+k+"-tail-"+str(n))
  let collect(f,k)=context {
    let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
    let p=oni-parts(f)
    if p==none{return f}
    pdf.artifact([#metadata((source:f, parts:p, kind:k, number:n, target:target(k,n)))<oni-aos-deferred-float> #block(width:100%,above:5pt,below:5pt,align(center,[#if k=="table"{[Table]}else{[Figure]} #n follows after References.]))])
  }
  {
    show figure.where(kind:image):f=>collect(f,"image")
    show figure.where(kind:table):f=>collect(f,"table")
    show table:q=>pdf.artifact([#metadata((source:q, kind:"plain-table"))<oni-aos-deferred-float> #block(above:5pt,below:5pt)[Uncaptioned table follows after References.]])
    show ref:r=>context{
      let e=r.element
      if e!=none and e.func()==figure and e.kind in (image,table) {
        let k=if e.kind==image {"image"}else{"table"}
        let n=counter(figure.where(kind:e.kind)).at(e.location()).first()
        link(target(k,n),[#if k=="image" { [Figure] }else{ [Table] } #n])
      }else{r}
    }
    set par(first-line-indent:(amount:.5in,all:true))
    show heading:set par(first-line-indent:0pt)
    slots.body
  }
  let ack=slots.at("acknowledgements",default:none)
  if not blind and has(ack){band("Acknowledgements");ack;parbreak()}
  let bib=slots.at("bib_entries",default:())
  if bib.len()>0 or has(slots.at("bibliography",default:none)){
    band("References")
    manual-and-structured-bib(slots,mode:"hanging",entries:bib,hanging-indent:24pt,leading:lead,entry-spacing:lead)
  }
  if has(slots.at("appendix",default:none)){band("Appendix");slots.appendix;parbreak()}
  context {
    let q=query(<oni-aos-deferred-float>).map(m=>m.value)
    for e in q.filter(e=>e.kind=="image")+q.filter(e=>e.kind!="image"){
      if e.kind=="plain-table" {e.source}else{
        let p=e.parts
        let caption()=if p.title!=none{block(width:100%,sticky:e.kind=="table",[#strong[#if e.kind=="table"{[Table]}else{[Figure]} #e.number.] #p.title])}
        [#metadata(none)#e.target]
        if e.kind=="table"{caption()}
        p.body
        if e.kind=="image"{v(5pt);caption()}
        if p.translated!=none{block(above:5pt,p.translated)}
        if p.note!=none{block(above:5pt,p.note)}
        p.footnotes
      }
    }
  }
}

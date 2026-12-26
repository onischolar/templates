#import "/__oni__/prelude.typ": latin-serif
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
  set page(paper:"a4",margin:31.75mm,numbering:"1",number-align:center+bottom,header:none)
  set text(font:latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"en")
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  let tel=get("contact_telephone")
  let first-note=[]
  if not blind{
    for (i,a) in correspond{
      let email=a.at("email",default:"")
      if has(email) or has(tel){first-note=[#names.at(i)#if has(email){[, #href(email)]}#if has(tel){[, Tel.: #tel]}]}
    }
  }
  let note-offset=if first-note==[]{0}else{1}
  set footnote(numbering:(n)=>numbering("1",n - note-offset))
  show footnote.entry:set text(size:12pt,top-edge:12pt,bottom-edge:0pt)
  show footnote.entry:set par(leading:lead,spacing:lead)
  block(width:100%,below:8pt,sticky:true,text(size:12pt,weight:"bold",meta.title))
  if names.len()>0{
    let author-line=authors.enumerate().map(((i,a))=>{
      let idx=unit(a).map(u=>units.position(v=>u.name==v.name)+1).dedup()
      [#names.at(i)#if idx.len()>0{super(idx.map(str).join(","))}]
    }).join([, ])
    [#author-line#if first-note!=[]{footnote(numbering:_=>[],first-note)}]
    parbreak()
    for (i,u) in units.enumerate(){
      [#super(str(i+1)) #if has(u.at("name_en",default:"")){u.name_en}else{u.name}]
      parbreak()
    }
  }
  let abs=slots.at("abstract",default:none)
  if has(abs){band("Abstract");abs;parbreak()}
  if get("keywords_list",d:()).len()>0{[#strong[Keywords:] #get("keywords_list",d:()).join("; ")];parbreak()}
  set heading(numbering:"1.1")
  show heading:k=>block(width:100%,above:lead+13.8pt,below:lead,sticky:true,strong([#if k.numbering!=none{counter(heading).display(k.numbering);h(.5em)}#k.body]))
  show ref:r=>context{let e=r.element;if e!=none and e.func()==heading and e.numbering==none{link(e.location(),e.body)}else{r}}
  set math.equation(numbering:"(1)",number-align:right)
  set figure(placement:none,gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.caption:c=>block(sticky:c.kind == table,width:100%,[#if c.numbering!=none{[#strong[#c.supplement #c.counter.display(c.numbering).] ]}#c.body])
  set table(stroke:(x:none,y:.5pt),inset:(x:5pt,y:3pt))
  {
    show figure.where(kind:image): f=>context{
      let number=counter(figure.where(kind:image)).at(f.location()).first()
      let target=label("oni-jouc-tail-figure-"+str(number))
      [#metadata((source:f, number:number, target:target))<oni-jouc-deferred-image>]
      block(width:100%,above:6pt,below:6pt,align(left,link(target,[Figure #number placed here.])))
    }
    set par(first-line-indent:(amount:.5in,all:true))
    show heading:set par(first-line-indent:0pt)
    show figure:set par(first-line-indent:0pt)
    show table.cell:set par(first-line-indent:0pt)
    slots.body
  }
  let ack=slots.at("acknowledgements",default:none)
  if not blind and has(ack){band("Acknowledgements");ack;parbreak()}
  if has(slots.at("appendix",default:none)){band("Appendix");slots.appendix;parbreak()}
  let bib=slots.at("bib_entries",default:())
  if bib.len()>0 or has(slots.at("bibliography",default:none)){
    band("References")
    slots.at("bib_manual", default: none);if bib.len()>0{oni-bib-default(mode:"hanging",entries:bib,hanging-indent:24pt,leading:lead,entry-spacing:lead)}
  }
  context {
    for deferred in query(<oni-jouc-deferred-image>){
      let entry=deferred.value
      let f=entry.source
      pagebreak(weak:true)
      let fig=figure(f.body,kind:"jouc-tail-image",supplement:[Figure],caption:if f.caption==none{none}else{f.caption.body},numbering:_=>str(entry.number),placement:none)
      [#fig#entry.target]
    }
  }
}

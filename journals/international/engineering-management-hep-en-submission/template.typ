#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let get(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in ("",none,[],())
  let blind=get("is_blind")==true
  let authors=if blind{()}else{get("authors",d:())}
  let names=authors.map(a=>if has(a.at("name_en",default:"")){a.name_en}else{a.name})
  let unit(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let units=authors.map(unit).flatten().dedup(key:u=>u.name)
  let selected=authors.position(a=>a.at("corresponding",default:false))
  let correspond=if authors.len()==0{()}else{let i=if selected==none{0}else{selected};((i,authors.at(i)),)}
  let lead=6pt
  let band(s)=block(width:100%,above:10pt,below:5pt,sticky:true,strong(s))
  let href(em)=link("mailto:"+em,em.replace(regex("[@._/+:-]"),m=>m.text+str(sym.zws)))
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:31.75mm,header:none,footer:none)
  set text(font:latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"en")
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set footnote(numbering:"1")
  if has(get("short_title")){block(width:100%,below:8pt,[Running title: #get("short_title")])}
  block(width:100%,below:8pt,sticky:true,text(size:12pt,weight:"bold",meta.title))
  if names.len()>0{
    let author-line=authors.enumerate().map(((i,a))=>{
      let idx=unit(a).map(u=>units.position(v=>u.name==v.name)+1).dedup()
      [#names.at(i)#if idx.len()>0{super(idx.map(n=>numbering("a",n)).join(","))}]
    }).join([, ])
    author-line
    parbreak()
    for (i,u) in units.enumerate(){
      [#super(numbering("a",i+1)) #if has(u.at("name_en",default:"")){u.name_en}else{u.name}]
      parbreak()
    }
    for a in authors.filter(a=>not correspond.any(x=>x.last()==a) and has(a.at("email",default:""))){block(width:100%,[#a.name: #href(a.email)])}
    let tel=get("contact_telephone")
    let mob=get("contact_mobile")
    let adr=get("contact_postal")
    for (i,a) in correspond{
      let em=a.at("email",default:"")
      if has(em) or has(tel) or has(mob) or has(adr){[#strong[Corresponding author:] #names.at(i)#if has(em){[, #href(em)]}#if has(tel){[, Tel.: #tel]}#if has(mob){[, Mobile: #mob]}#if has(adr){[, #adr]}];parbreak()}
    }
  }
  let abs=slots.at("abstract",default:none)
  if has(abs){band("Abstract");abs;parbreak()}
  if get("keywords_list",d:()).len()>0{[#strong[Keywords:] #get("keywords_list",d:()).join(", ")];parbreak()}
  set heading(numbering:"1.1")
  show heading:k=>block(width:100%,above:if k.level<=2{15pt}else{lead},below:lead,sticky:true,strong([#if k.numbering!=none{counter(heading).display(k.numbering);h(.5em)}#k.body]))
  show ref:r=>context{let e=r.element;if e!=none and e.func()==heading and e.numbering==none{link(e.location(),e.body)}else{r}}
  set math.equation(numbering:"(1)",number-align:right)
  set figure(placement:none,gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.caption:c=>block(sticky:c.kind == table,width:100%,[#if c.numbering!=none{[#strong[#c.supplement #c.counter.display(c.numbering).] ]}#c.body])
  set table(inset:(x:5pt,y:3pt),align:(x,y)=>if x==0 {left+top}else{center+top})
  show table.cell:set par(leading:2pt,spacing:2pt)
  let nomen=get("nomenclature")
  if has(nomen){band("Nomenclature");nomen;parbreak()}
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:image):f=>context{
    let parts=oni-parts(f)
    if parts==none {return f}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.get())}
    if parts.title!=none {
      [#metadata((n:n,body:parts.title,translated:parts.translated,note:parts.note)) <fem-leg>]
    }
    block(width:100%,above:lead,below:lead,{
      align(center,parts.body)
      align(center,strong[Fig. #n])
      parts.footnotes
    })
  }
  {
    set par(first-line-indent:(amount:14.2pt,all:true))
    slots.body
  }
  let ack=slots.at("acknowledgements",default:none)
  if not blind and has(ack){band("Acknowledgements");ack;parbreak()}
  let ds=if blind{()}else{(
    ("Funding",get("funding_statement")),
    ("Competing interests",get("competing_interests")),
    ("Ethics approval",get("ethics_approval")),
    ("Consent",get("consent_statement")),
    ("Author contributions",get("author_contributions")),
  )}
  let data=get("data_availability")
  if has(data) or ds.any(d=>has(d.last())){
    band("Declarations")
    for (s,v) in ds+ (("Data, material and code availability",data),){
      if has(v){[#strong[#s:] #v];parbreak()}
    }
  }
  let bib=slots.at("bib_entries",default:())
  if bib.len()>0 or has(slots.at("bibliography",default:none)){
    band("References")
    slots.at("bib_manual", default: none);if bib.len()>0{oni-bib-default(mode:"hanging",entries:bib,hanging-indent:24pt,leading:lead,entry-spacing:lead)}
  }
  if has(slots.at("appendix",default:none)){
    let parts=slots.appendix.at("children",default:(slots.appendix,))
    let starts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).depth==1)
    for i in range(calc.max(1,starts.len())){
      let letter=numbering("A",i+1)
      let from=if i==0{0}else{starts.at(i)}
      let to=starts.at(i+1,default:parts.len())
      for c in (heading,figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>band([Appendix #letter #if h.body!=[Appendix]{h.body}])
        set figure(numbering:n=>letter+str(n))
        set math.equation(numbering:n=>[(#(letter+str(n)))])
        if starts.len()==0{heading[Appendix]}
        parts.slice(from,to).join()
      }
    }
  }
  context{
    let legs=query(<fem-leg>)
    if legs.len()>0{
      band("Figure captions")
      for e in legs{
        [#link(e.location(),[Fig. #e.value.n.]) #e.value.body]
        if e.value.translated!=none {parbreak(); e.value.translated}
        if e.value.note!=none {parbreak();e.value.note}
        parbreak()
      }
    }
  }
}

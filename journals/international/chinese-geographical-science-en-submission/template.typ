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
  let correspond=authors.enumerate().filter(((_,a))=>a.at("corresponding",default:false))
  let lead=6pt
  let band(s)=block(width:100%,above:10pt,below:5pt,sticky:true,strong(s))
  let href(em)=link("mailto:"+em,em.replace(regex("[@._/+:-]"),m=>m.text+str(sym.zws)))
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:25.4mm,header:none,footer:none)
  set text(font:latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"en")
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  let f=get("foundation_item")
  let first-note=[]
  if not blind{
    if has(f){first-note+=[#strong[Foundation item:] #f]}
    for (i,a) in correspond{
      let email=a.at("email",default:"")
      if first-note!=[]{first-note+=linebreak()}
      first-note+=[#strong[Corresponding author:] #names.at(i)#if has(email){[, #href(email)]}]
    }
  }
  let note-offset=if first-note==[]{0}else{1}
  set footnote(numbering:(n)=>numbering("1",n - note-offset))
  show footnote.entry:set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
  show footnote.entry:set par(leading:3pt,spacing:3pt)
  block(width:100%,below:8pt,sticky:true,text(size:15pt,weight:"bold",meta.title))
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
  show heading:k=>block(width:100%,above:10pt,below:4pt,sticky:true,strong([#if k.numbering!=none{counter(heading).display(k.numbering);h(.5em)}#k.body]))
  show ref:r=>context{let e=r.element;if e!=none and e.func()==heading and e.numbering==none{link(e.location(),e.body)}else{r}}
  set math.equation(numbering:"(1)",number-align:right)
  set figure(placement:none,gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.caption:c=>block(sticky:c.kind == table,width:100%,[#if c.numbering!=none{[#strong[#c.supplement #c.counter.display(c.numbering).] ]}#c.body])
  set table(stroke:(x:none,y:.5pt),inset:(x:5pt,y:3pt))
  let tex=get("table_notes").split("\n")
  let b=slots.body
  let raw=if b.has("children"){b.children}else{(b,)}
  let figs=()
  let tabs=()
  {
  set par(first-line-indent:(amount:18pt,all:true))
  show heading:set par(first-line-indent:0pt)
  show figure.caption:set par(first-line-indent:0pt)
  show table:set par(first-line-indent:0pt)
  for x in raw{
    if x.func()==figure and x.kind in (image,table){
      if x.kind==table{
        tabs.push(x)
        let mark=[Table #tabs.len()]
        block(width:100%,height:0pt,above:0pt,below:0pt,{
          place(right,dx:13mm,text(size:8pt,if x.has("label"){link(x.label,mark)}else{mark}))
        })
      }else{figs.push(x)}
    }else{x}
  }
  }
  let data=get("data_availability")
  if has(data){band("Data Availability");data;parbreak()}
  let ack=slots.at("acknowledgements",default:none)
  if not blind and has(ack){band("Acknowledgements");ack;parbreak()}
  if has(slots.at("appendix",default:none)){band("Appendix");slots.appendix;parbreak()}
  let bib=slots.at("bib_entries",default:())
  if bib.len()>0 or has(slots.at("bibliography",default:none)){
    band("References")
    slots.at("bib_manual", default: none);oni-bib-default(mode:"hanging",entries:bib,hanging-indent:24pt,leading:lead,entry-spacing:lead)
  }
  if figs.len()>0 or tabs.len()>0{pagebreak(weak:true)}
  for x in figs{x}
  for (i,x) in tabs.enumerate(){
    x
    let nt=tex.at(i,default:"")
    if has(nt){block(width:100%,above:4pt,below:6pt,text(size:10pt,nt))}
  }
}

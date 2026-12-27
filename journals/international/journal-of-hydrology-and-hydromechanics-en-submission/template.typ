#import "/__oni__/prelude.typ": latin-serif
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],())
  let blind=get("is_blind")==true
  let au=if blind{()}else{get("authors",d:())}
  let who(a)=if has(a.at("name_en",default:"")){a.name_en}else{a.name}
  let units(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name)).dedup(key:u=>u.name)
  let all=au.map(units).flatten().dedup(key:u=>u.name)
  let uid(u)=str(all.position(v=>v.name==u.name)+1)
  let unit(u)=if has(u.at("name_en",default:"")){u.name_en}else{u.name}
  let lead=16.4pt
  let gap=lead+8pt
  set document(title:meta.title,author:au.map(who))
  set page(paper:"a4",margin:25.4mm,header:none,footer:none)
  set text(font:latin-serif,size:12pt,top-edge:11.2pt,bottom-edge:0pt,lang:"en")
  set par(leading:lead,spacing:gap,justify:true,first-line-indent:0pt)
  set par.line(numbering:n=>text(size:11pt,str(n)),number-clearance:14pt,numbering-scope:"document",number-margin:left)
  set heading(numbering:none)
  show heading:h=>block(width:100%,above:gap+27.6pt,below:gap,sticky:true,text(size:12pt,weight:"bold",if h.depth==1{upper(h.body)}else{h.body}))
  show ref:r=>context{
    let e=r.element
    if e==none {r}
    else if e.func()==heading and e.numbering==none{link(e.location(),e.body)}
    else if e.func()==figure {
      let d=query(<jhh-destination>).find(m=>m.value==e.location())
      if d==none{r}else{
        let supplement=if r.supplement==auto{e.supplement}else{r.supplement}
        link(d.location(),[#supplement #numbering(e.numbering,..e.counter.at(e.location()))])
      }
    } else {r}
  }
  show figure.where(kind:image):set figure(supplement:[Fig.])
  set figure(placement:none)
  set table(stroke:(x:.4pt,y:.4pt),inset:(x:6pt,y:5pt))
  set math.equation(numbering:"(1)",number-align:right)
  set footnote(numbering:"1")
  show footnote.entry:set par.line(numbering:none)
  [#text(size:14pt,top-edge:13.1pt,meta.title)]
  parbreak()
  if au.len()>0{
    let is-cor(a)=a.at("corresponding",default:false)==true
    au.map(a=>{
      let u=units(a)
      [#who(a)] + if u.len()>0{super(u.map(uid).join(","))}else{[]} + if is-cor(a){super("*")}else{[]}
    }).join([, ])
    parbreak()
    for (i,u) in all.enumerate(){[#super(str(i+1)) #unit(u)];parbreak()}
    for a in au.filter(is-cor){
      let e=a.at("email",default:"")
      if has(e){[#"*Corresponding author: E-mail: " #link("mailto:"+e,e)];parbreak()}
    }
  }
  let ab=slots.at("abstract",default:none)
  let keys=get("keywords_list",d:())
  if has(ab){v(27.6pt,weak:true);[#strong[Abstract:] #ab];parbreak()}
  if keys.len()>0{v(27.6pt,weak:true);[#strong[Keywords:] #keys.join("; ")];parbreak()}
  let appendix=slots.at("appendix",default:none)
  {
    set par(first-line-indent:(amount:11.35pt,all:true))
    show figure:f=>context{
      let tab=f.kind==table or f.body.func()==table
      let n=if f.numbering==none{[]}else{f.counter.display(f.numbering)}
      let cap=if f.caption==none{none}else{f.caption.body}
      pdf.artifact([#metadata((origin:f.location(),is-table:tab,num:n,body:f.body,cap:cap)) <jhh-list>])
      if has(cap){
        block(width:100%,above:lead,below:lead,[
          #text(size:9pt)[#strong[#if tab{[Table]}else{[Fig.]} #n.] #cap]
        ])
      }
    }
    show table:t=>pdf.artifact([#metadata((origin:none,is-table:true,num:[],body:t,cap:none)) <jhh-list>])
    slots.body
    if has(appendix){heading([Appendix]);appendix;parbreak()}
  }
  let ack=slots.at("acknowledgements",default:none)
  if not blind and has(ack){[#emph[Acknowledgements.] #ack];parbreak()}
  let refs=slots.at("bib_entries",default:())
  if refs.len()>0 or has(slots.at("bibliography",default:none)){
    heading([References])
    (slots.at("bib_manual", default: none));if refs.len()>0{oni-bib-default(mode:"hanging",entries:refs,hanging-indent:11.35pt,leading:lead,entry-spacing:gap)}
  }
  context{
    for it in query(<jhh-list>){
      let v=it.value
      pagebreak(weak:true)
      if v.origin!=none{pdf.artifact([#metadata(v.origin) <jhh-destination>])}
      let label=if v.is-table{[Table]}else{[Fig.]}
      let caption=if has(v.cap){text(size:9pt)[#link(it.location(),strong([#label #v.num.])) #v.cap]}else{[]}
      if v.is-table and has(caption){block(width:100%,below:lead,sticky:true,caption)}
      if v.is-table{set figure.caption(position:top);v.body}
      else{
        let pieces=v.body.fields().at("children",default:(v.body,))
        pieces.first()
        if has(caption){block(width:100%,above:lead,caption)}
        if pieces.len()>1{set figure.caption(position:top);pieces.slice(1).join()}
      }
    }
  }
}

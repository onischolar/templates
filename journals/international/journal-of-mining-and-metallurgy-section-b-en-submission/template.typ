#import "/__oni__/prelude.typ": latin-serif
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in ("",none,[],())
  let blind=get("is_blind")==true
  let au=if blind{()}else{get("authors",d:())}
  let who(a)=if has(a.at("name_en",default:"")){a.name_en}else{a.name}
  let units(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name)).dedup(key:u=>u.name)
  let orgs=au.map(units).flatten().dedup(key:u=>u.name)
  let uid(u)=str(orgs.position(v=>v.name==u.name)+1)
  let unit(u)=if has(u.at("name_en",default:"")){u.name_en}else{u.name}
  let lead=2.6pt
  let after=lead+6pt
  let band(s)=block(width:100%,sticky:true,above:after+6pt,below:6pt,strong(s))
  set document(title:meta.title,author:au.map(who))
  set page(paper:"a4",margin:25.4mm,header:none,footer:none)
  set text(font:latin-serif,size:12pt,top-edge:11.2pt,bottom-edge:0pt,lang:"en")
  set par(leading:lead,spacing:after,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:h=>block(width:100%,above:after+6pt,below:6pt,sticky:true,text(size:12pt,weight:"bold",h.body))
  show ref:r=>context{let e=r.element;if e!=none and e.func()==heading and e.numbering==none{link(e.location(),e.body)}else{r}}
  set figure(placement:none,gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):set footnote(numbering:"a")
  show figure.where(kind:table):set text(size:11pt)
  set table(stroke:(x,y)=>if y==0{(bottom:.5pt)}else{none},inset:(x:5pt,y:4pt))
  show table:t=>block(stroke:(top:.5pt,bottom:.5pt),breakable:true,t)
  set math.equation(numbering:"(1)",number-align:right)
  set footnote(numbering:"1")
  block(width:100%,sticky:true,above:0pt,below:after,align(center,text(size:14pt,weight:"bold",meta.title)))
  if au.len()>0{
    align(center,au.map(a=>{
      let u=units(a)
      [#who(a)]+if u.len()>0{super(u.map(uid).join(","))}else{[]}
    }).join([, ]))
    parbreak()
    for (i,u) in orgs.enumerate(){align(center,[#super(str(i+1)) #unit(u)]);parbreak()}
    for a in au{
      let e=a.at("email",default:"")
      let o=a.at("orcid",default:"")
      if has(e) or has(o){
        let lines=()
        if has(e){
          let em=link("mailto:"+e,e)
          lines.push(if a.at("corresponding",default:false)==true{underline(em)}else{em})
        }
        if has(o){
          let url=if o.starts-with("https://orcid.org/"){o}else{"https://orcid.org/"+o}
          lines.push([ORCID: #link(url,o)])
        }
        [#who(a): #lines.join([; ])]
        parbreak()
      }
    }
  }
  let ab=slots.at("abstract",default:none)
  let key=get("keywords_list",d:())
  if has(ab){band([Abstract]);ab;parbreak()}
  if key.len()>0{[#strong[Keywords:] #key.join("; ")];parbreak()}
  {
    show figure:f=>context{
      if f.caption!=none and f.numbering!=none{
        let n=f.counter.display(f.numbering)
        [#metadata((table: f.kind==table or f.body.func()==table, num:n, cap:f.caption.body, place:f.location())) <jmmb-caption>]
      }
      f
    }
    slots.body
    let ap=slots.at("appendix",default:none)
    if has(ap){band([Appendix]);ap;parbreak()}
  }
  if not blind{
    let ack=slots.at("acknowledgements",default:none)
    if has(ack){band([Acknowledgments]);ack;parbreak()}
    for (k,s) in (("author_contributions",[Author contributions]),("data_availability",[Data availability]),("conflict_statement",[Conflict of interest])){
      let value=get(k)
      if has(value){band(s);value;parbreak()}
    }
  }
  let refs=slots.at("bib_entries",default:())
  if refs.len()>0 or has(slots.at("bibliography",default:none)){
    band([References])
    slots.at("bib_manual", default: none);if refs.len()>0{oni-bib-default(mode:"hanging",entries:refs,hanging-indent:20pt,leading:lead,entry-spacing:lead)}
  }
  context{
    let captions=query(<jmmb-caption>).map(x=>x.value)
    for is-table in (false,true){
      let group=captions.filter(x=>x.table==is-table)
      if group.len()>0{
        pagebreak(weak:true)
        band(if is-table{[Table captions]}else{[Figure captions]})
        for x in group{
          let label=if is-table{[Table]}else{[Fig.]}
          [#link(x.place,[#label #x.num.]) #x.cap]
          parbreak()
        }
      }
    }
  }
}

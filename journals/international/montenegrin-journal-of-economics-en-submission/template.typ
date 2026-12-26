
#import "/__oni__/prelude.typ": latin-sans
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",(),[])
  let part=get("document_part",d:"anonymous")
  let blind=get("is_blind")==true or part=="anonymous"
  let au=if blind{()}else{get("authors",d:())}
  let names=au.map(a=>if has(a.at("name_en",default:"")){a.name_en}else{a.name})
  let own(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name)).dedup(key:u=>u.name)
  let href(u,s)=link(u,s.replace(regex("[@._/+:-]"),m=>m.text+str(sym.zws)))
  let lead=1.65pt
  set document(title:if meta.title==""{"Untitled manuscript"}else{meta.title},author:names)
  set page(paper:"a4",margin:1in,header:none,footer:none)
  set text(font:("Franklin Gothic Book",)+latin-sans,size:11pt,top-edge:11pt,bottom-edge:0pt,lang:"en")
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  let title=get("title")
  let a=slots.at("abstract",default:none)
  let key=get("keywords_list",d:())
  let jel=get("jel_classification")
  let rows=(("Purpose",get("abstract_purpose")),("Methodology",get("abstract_methodology")),("Approach",get("abstract_approach")),("Findings",get("abstract_findings"))).filter(r=>has(r.last()))
  let front()={
    if (part=="title-page" and rows.len()>0) or has(a) or rows.len()>0{
      block(width:100%,above:11pt,below:lead,sticky:true,strong("Abstract"))
      if rows.len()>0 and (part=="title-page" or not has(a)){
        for (s,v) in rows{[#strong(s): #v];parbreak()}
      }else if has(a){a;parbreak()}
    }
    if key.len()>0{[#strong[Keywords:] #key.join("; ")];parbreak()}
    if has(jel){[#strong[JEL classification:] #jel];parbreak()}
  }
  let byline()={
    for (i,a) in au.enumerate(){
      block(width:100%,below:lead,breakable:true,{
        strong(names.at(i))
        let r=a.at("academic_title",default:"")
        if has(r){[, #r]}
        if a.at("corresponding",default:false){[ (corresponding author)]}
        for u in own(a){
          parbreak();if has(u.at("name_en",default:"")){u.name_en}else{u.name}
        }
        let e=a.at("email",default:"")
        if has(e){parbreak();href("mailto:"+e,e)}
        for k in ("address","phone","position"){let v=a.at(k,default:"");if has(v){parbreak();v}}
      })
    }
  }
  if part!="title-page" or not blind{
    if has(title){block(width:100%,below:11pt,sticky:true,strong(title))}
    byline()
    front()
  }else{
    if has(title){strong(title)}
  }
  if part=="title-page" and not blind{
    for k in ("author-note","acknowledgements","funding","author-contributions"){
      let v=slots.at(k,default:none)
      if has(v){parbreak();v}
    }
  }
  if part!="title-page"{
    let body-excluded(body)={
      let n=if body.has("text"){lower(body.text)}else{""}
      n in ("introduction","conclusion","conclusions") or n.starts-with("appendix")
    }
    let h-num(e)={
      let cut=query(selector(heading).before(e.location(),inclusive:true))
      let next=(0,0,0)
      for k in cut{
        if k.level <= 3 and not body-excluded(k.body){
          let i=k.level - 1
          if i==0 or next.at(i - 1)>0{
            next=next.enumerate().map(((j,v))=>if j==i{v + 1}else if j > i{0}else{v})
          }
        }
      }
      if e.level <= 3 and next.at(e.level - 1)>0 and not body-excluded(e.body){next.slice(0,e.level).map(str).join(".")}else{""}
    }
    show heading:k=>context {
      let n=h-num(k)
      block(width:100%,above:if k.level==1{11pt}else{6pt},below:lead,sticky:true,[
        #if has(n){strong(n);h(.45em)}#strong(k.body)
      ])
    }
    show ref:r=>context {
      let e=r.element
      if e!=none and e.func()==heading{
        let n=h-num(e)
        link(e.location(),if has(n){n}else{e.body})
      }else{r}
    }
    set figure(placement:none,gap:6pt)
    show figure:set figure.caption(position:top)
    show figure.where(kind:table):set block(breakable:true)
    show figure.caption:c=>block(sticky:c.kind == table,width:100%,{
      set par(first-line-indent:0pt)
      if c.numbering!=none{[#strong[#c.supplement #c.counter.display(c.numbering).] #c.body]}else{c.body}
    })
    set table(stroke:.4pt,inset:(x:4pt,y:2pt))
    set math.equation(numbering:"(1)",number-align:right)
    set footnote(numbering:"1")
    {set par(first-line-indent:(amount:19.8pt,all:true),spacing:lead+6pt);slots.body}
    let ack=slots.at("acknowledgements",default:none)
    if not blind and has(ack){
      block(width:100%,above:11pt,below:lead,sticky:true,strong("Acknowledgements"))
      ack
    }
    let rr=slots.at("bib_entries",default:())
    if rr.len()>0 or slots.at("bibliography",default:none) not in (none,[],[ ]){
      block(width:100%,above:11pt,below:lead,sticky:true,strong("References"))
      slots.at("bib_manual", default: none)
      if rr.len()>0{oni-bib-default(mode:"hanging",entries:rr,hanging-indent:22pt,leading:lead,entry-spacing:lead)}
    }
    if has(slots.at("appendix",default:none)){{set par(first-line-indent:(amount:19.8pt,all:true),spacing:lead+6pt);slots.appendix}}
  }
}

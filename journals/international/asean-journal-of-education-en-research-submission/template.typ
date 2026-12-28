#import "/__oni__/prelude.typ": latin-serif, oni-parts
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      set block(above: step, below: step);it
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
  let get(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],())
  let blind=get("is_blind")==true
  let au=if blind{()}else{get("authors",d:())}
  let nm(a)=if has(a.at("name_en",default:"")){a.name_en}else{a.name}
  let own(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let pool=au.map(own).flatten()
  let ks=pool.map(u=>u.name).dedup()
  let sz=9pt
  let gap=1.35pt
  let tab=28.35pt
  let fn(f,p,w:"regular")=text(size:p,top-edge:p,bottom-edge:0pt,weight:w,f)
  let tag(t,p:9.5pt,left:0pt)=block(width:100%,sticky:true,above:9pt,below:3pt,pad(left:left,fn(t,p,w:"bold")))
  let field(t,v)=if has(v){tag(t);v;parbreak()}
  let as-link(u,s)=link(u,s.replace(regex("[@./_-]"),m=>m.text+str(sym.zws)))
  let orcid(a)={
    let id=a.at("orcid",default:"")
    if has(id){
      let u=if id.starts-with("https://orcid.org/"){id}else{"https://orcid.org/"+id}
      as-link(u,u)
    }
  }
  set document(title:meta.title,author:au.map(nm))
  set page(paper:"a4",margin:(left:35mm,top:35mm,right:25mm,bottom:25mm),
    header:none,footer:none)
  set text(font:latin-serif,lang:"en",size:sz,top-edge:sz,bottom-edge:0pt)
  set par(justify:true,leading:gap,spacing:gap,first-line-indent:(amount:tab,all:true))
  block(width:100%,below:10pt,sticky:true,{
    set par(justify:false,first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
    align(center,fn(meta.title,12pt,w:"bold"))
  })
  if au.len()>0{
    let by=au.map(a=>{
      let ns=own(a).map(u=>u.name).dedup().map(k=>str(ks.position(x=>x==k)+1))
      [#nm(a)#if ns.len()>0{super(ns.join(","))}#if a.at("corresponding",default:false)==true{super([\*])}]
    })
    block(width:100%,below:6pt,align(center,fn(by.join(", ",last:" & "),9.5pt,w:"bold")))
    for (i,k) in ks.enumerate(){
      let tr=pool.find(u=>u.name==k and has(u.at("name_en",default:"")))
      let title=if tr==none{k}else{tr.name_en}
      block(width:100%,above:0pt,below:0pt,align(center,fn([#super(str(i+1))#h(.18em)#title],9.5pt)))
    }
  }
  field("Abstract",slots.at("abstract",default:none))
  let kw=get("keywords_list",d:())
  if kw.len()>0{
    block(width:100%,above:5pt,{set par(first-line-indent:0pt);[#strong[Keywords:] #kw.join(", ")]})
  }
  let cs=au.filter(a=>a.at("corresponding",default:false)==true)
  if cs.len()>0{
    block(width:100%,above:7pt,below:4pt,{
      set par(first-line-indent:0pt,justify:false,leading:1.2pt,spacing:1.2pt)
      line(length:1.5in,stroke:.4pt)
      v(3pt)
      fn([\*Corresponding Author],8pt,w:"bold")
      for a in cs{
        let em=a.at("email",default:"")
        let o=orcid(a)
        if has(em){linebreak();fn([Email: #as-link("mailto:"+em,em)],8pt,w:"bold")}
        if has(o){linebreak();fn([ORCID iD: #o],8pt,w:"bold")}
      }
    })
  }
  set heading(numbering:none)
  show heading:e=>if e.level==1{tag(e.body)}else{tag(e.body,p:9pt,left:.75in)}
  set figure(placement:none,gap:4pt)
  set figure.caption(separator:[ ])
  show figure.caption:c=>fn(c,9pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show footnote.entry: set text(size:8pt,top-edge:8pt,bottom-edge:0pt)
  set table(stroke:(_,y)=>(top:if y==0 {.45pt},bottom:if y==0 {.35pt}),inset:(x:4pt,y:2pt))
  show table:set par(first-line-indent:0pt,leading:gap,spacing:gap)
  let ruled-table(it)={
    set par(first-line-indent:0pt,leading:gap,spacing:gap)
    let cells=it.children
    let c=it.columns.len()
    let headed=cells.len()>0 and cells.first().func()==table.header
    let hs=if headed{cells.first().children}else{cells.slice(0,calc.min(c,cells.len()))}
    let body=if headed{cells.slice(1)}else{cells.slice(hs.len())}
    let cell-ok(x)=x.func()==table.cell and x.fields().at("rowspan",default:1)==1 and x.fields().at("colspan",default:1)==1 and x.fields().at("x",default:auto)==auto and x.fields().at("y",default:auto)==auto
    let simple=c>0 and hs.len()==c and body.len()>0 and calc.rem(body.len(),c)==0 and (hs+body).all(cell-ok)
    if simple{
      let opts=it.fields()
      let _=opts.remove("children")
      opts.insert("stroke",none)
      let edge()=table.cell(colspan:c,inset:0pt,stroke:(left:none,right:none,top:.45pt,bottom:.45pt),block(height:1.6pt))
      let heads=hs.map(h=>{
        let a=h.fields()
        let b=a.remove("body")
        table.cell(..a,strong(b))
      })
      table(..opts,table.header(edge(),..heads),table.hline(y:2,stroke:.35pt),..body,table.footer(edge()))
    }else{it}
  }
  show table:t=>{
    if t.children.any(x=>x.func()==table.hline or x.func()==table.vline or x.func()==table.footer or (x.func()==table.header and x.children.any(y=>y.func()==table.hline or y.func()==table.vline))) {t}else{{
      show table.cell: c => if c.y==0 {strong(c)} else {c}
      align(left,block(breakable:true,stroke:(top:.45pt,bottom:.45pt),inset:(top:1.6pt,bottom:1.6pt),block(breakable:true,stroke:(bottom:.45pt),t)))
    }}
  }
  show figure.where(kind:table): f => {
    let parts=oni-parts(f)
    if parts==none or parts.body.func()!=table {return f}
    let whole=block({
      set par(first-line-indent:0pt,hanging-indent:0pt)
      if parts.above and parts.caption!=none {parts.captions;v(figure.gap,weak:true)}
      align(center,ruled-table(parts.body))
      if not parts.above and parts.caption!=none {v(figure.gap,weak:true);parts.captions}
      if parts.note!=none {block(above:.35em,align(left,text(size:.85em,parts.note)))}
      parts.footnotes
    })
    if f.placement==none {whole}else{place(f.placement,scope:f.scope,float:true,whole)}
  }
  slots.body
  if not blind{field("Acknowledgements",slots.at("acknowledgements",default:none))}
  field("Author Contributions",if blind{get("blind_contributions")}else{get("author_contributions")})
  let oo=au.filter(a=>has(a.at("orcid",default:"")))
  if oo.len()>0{
    tag("ORCID iD")
    for a in oo{[#nm(a): #orcid(a)];parbreak()}
  }
  field("Conflict of Interest",if blind{get("blind_conflict")}else{get("conflict_statement")})
  field("Declaration of Generative Artificial Intelligence Usage",if blind{get("blind_ai")}else{get("ai_statement")})
  let rr=slots.at("bib_entries",default:())
  if rr.len()>0 or has(slots.at("bibliography",default:none)){
    tag("References")
    (slots.at("bib_manual", default: none));oni-bib-default(mode:"hanging",entries:rr,hanging-indent:tab,leading:gap,entry-spacing:gap)
  }
  if has(slots.at("appendix",default:none)){slots.appendix}
}

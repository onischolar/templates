
#import "/__oni__/prelude.typ": latin-sans
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      block(above: step, below: step, it)
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
  let get(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",(),[])
  let blind=get("is_blind")==true
  let au=if blind{()}else{get("authors",d:())}
  let names=au.map(a=>if has(a.at("name_en",default:"")){a.name_en}else{a.name})
  let own(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name)).dedup(key:u=>u.name)
  let keys=au.map(a=>own(a)).flatten().map(u=>u.name).dedup()
  let unit(k)={
    let found=au.map(a=>own(a)).flatten().filter(u=>u.name==k)
    let en=found.filter(u=>has(u.at("name_en",default:"")))
    if en.len()>0{en.first().name_en}else{k}
  }
  let at(v,p:10pt,w:"regular",i:"normal")=text(font:("Arial",) + latin-sans,size:p,top-edge:p,bottom-edge:0pt,weight:w,style:i,v)
  let href(u,s)=link(u,s.replace(regex("[@._/+:-]"),m=>m.text+str(sym.zws)))
  let lead=1.55pt
  let h1=counter("em-main-section")
  let h2=counter("em-sub-section")
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(left:42.55pt,right:70.85pt,top:56.40pt,bottom:49.65pt),
    header-ascent:0%,footer-descent:0%,
    header:place(top+left,dx:14.25pt,dy:19.3pt,at("E&M Economics and Management")),
    footer:context place(top+left,dx:25.15pt,dy:24.16pt,at(str(counter(page).get().first()),p:8pt)))
  set text(font:("Arial",) + latin-sans,size:10pt,top-edge:10pt,bottom-edge:0pt,lang:"en")
  set par(justify:true,leading:lead,spacing:lead+1pt,first-line-indent:0pt)
  set par.line(numbering:n=>at(str(n),p:8pt),numbering-scope:"document",number-margin:left,number-clearance:10pt)
  block(width:100%,below:17.55pt,sticky:true,at(meta.title,p:16pt,w:"bold"))
  if au.len()>0{
    block(width:100%,below:17.55pt,sticky:true,{
      set text(size:12pt,top-edge:12pt,weight:"bold",style:"italic")
      for (i,a) in au.enumerate(){
        if i>0{[, ]}
        names.at(i)
        let ix=own(a).map(u=>str(keys.position(k=>k==u.name)+1))
        if ix.len()>0{super(ix.join(","))}
      }
    })
    block(width:100%,below:14.55pt,breakable:true,{
      set text(style:"italic")
      for (i,k) in keys.enumerate(){
        [#super(str(i+1))#unit(k)]
        for (j,a) in au.enumerate(){
          if own(a).at(0,default:(name:"")).name==k{
            let e=a.at("email",default:"")
            let o=a.at("orcid",default:"")
            if has(e) or has(o) or a.at("corresponding",default:false){
              [, #if au.len()>1{[#names.at(j): ]}]
              if has(o){let u=if o.starts-with("https://orcid.org/"){o}else{"https://orcid.org/"+o};[ORCID #href(u,o)]}
              if has(e) and has(o){[, ]}
              if has(e){href("mailto:"+e,e)}
              if a.at("corresponding",default:false){[ (corresponding author)]}
            }
          }
        }
        parbreak()
      }
      for (i,a) in au.enumerate(){
        if own(a).len()==0{
          let e=a.at("email",default:"")
          let o=a.at("orcid",default:"")
          if has(e) or has(o) or a.at("corresponding",default:false){
            [#names.at(i)#if has(o){let u=if o.starts-with("https://orcid.org/"){o}else{"https://orcid.org/"+o};[, ORCID #href(u,o)]}#if has(e){[, #href("mailto:"+e,e)]}#if a.at("corresponding",default:false){[ (corresponding author)]}]
            parbreak()
          }
        }
      }
    })
  }
  let abs=slots.at("abstract",default:none)
  let kw=get("keywords_list",d:())
  let j=get("jel_classification")
  if has(abs){block(width:100%,below:12.55pt,breakable:true,emph([#strong[Abstract:] #abs]))}
  if kw.len()>0{block(width:100%,below:12.55pt,emph([#strong[Keywords:] #kw.join(", ")]))}
  if has(j){block(width:100%,below:12.55pt,emph([#strong[JEL Classification:] #j]))}
  set par(first-line-indent:(amount:5mm,all:false))
  set heading(numbering:none)
  let names-of(body)=if body.has("text"){body.text}else if body.has("body"){if body.body.has("text"){body.body.text}else{""}}else{""}
  let excluded(body)={let n=lower(names-of(body));n in ("introduction","conclusion","conclusions") or n.starts-with("appendix")}
  show heading:k=>block(width:100%,above:11.55pt,below:2.55pt,sticky:true,{
    set par(first-line-indent:0pt)
    if k.level==1{
      h2.update(0)
      if not excluded(k.body){
        h1.step()
        context [#at([#h1.display("1")],p:12pt,w:"bold") #at(k.body,p:if k.level==1{12pt}else{10pt},w:"bold")]
      }else{at(k.body,p:if k.level==1{12pt}else{10pt},w:"bold")}
    }else if k.level==2{
      h2.step()
      context [#if h1.get().first()>0{strong[#{h1.display("1")}.#h2.display("1")];h(.4em)}#at(k.body,p:if k.level==1{12pt}else{10pt},w:"bold")]
    }else{emph(k.body)}
  })
  show ref: r=>context {
    let e=r.element
    if e!=none and e.func()==heading and e.level<=2 and not excluded(e.body){
      let loc=e.location()
      let hs=query(selector(heading).before(loc,inclusive:true))
      let main=hs.filter(k=>k.level==1 and not excluded(k.body))
      let a=main.len()
      let b=if a>0{query(selector(heading.where(level:2)).after(main.last().location()).before(loc,inclusive:true)).len()}else{0}
      link(loc,if e.level==2 and a>0{str(a)+"."+str(b)}else if a>0{str(a)}else{e.body})
    }else if e!=none and e.func()==heading{link(e.location(),e.body)}
    else if e!=none and e.func()==figure and e.numbering!=none and e.kind in (image,table){
      let loc=e.location()
      let n=counter(figure.where(kind:e.kind)).at(loc)
      link(loc,[#if e.kind==table{[Tab.]}else{[Fig.]}~#numbering(e.numbering,..n)])
    }
    else{r}
  }
  set figure(placement:none,gap:3pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.caption:c=>block(sticky:c.kind == table,width:100%,{
    set par(first-line-indent:0pt,justify:false)
    if c.numbering!=none{
      let prefix=if c.kind==table{"Tab."}else if c.kind==image{"Fig."}else{c.supplement}
      strong([#prefix #c.counter.display(c.numbering): #c.body])
    }else{strong(c.body)}
  })
  set table(stroke:.4pt,inset:(x:4pt,y:2pt))
  show table:set text(size:10pt)
  show figure.where(kind:table):f=>context {
    if f.placement==none and measure(f.body,width:300pt).height>210pt{
      block(width:100%,breakable:true,{
        if f.caption!=none{block(sticky:true,above:0pt,below:f.gap,f.caption)}
        {show block:set block(breakable:true);f.body}
      })
    }else{f}
  }
  set math.equation(numbering:"(1)",number-align:right)
  slots.body
  let ack=slots.at("acknowledgements",default:none)
  let f=get("funding_statement")
  if not blind and (has(ack) or has(f)){
    block(width:100%,above:11.55pt,below:2.55pt,sticky:true,at("Acknowledgements",p:12pt,w:"bold"))
    if has(ack){ack;parbreak()}
    if has(f){f;parbreak()}
  }
  let ai=get("ai_use_disclosure")
  if has(ai){block(width:100%,above:11.55pt,breakable:true,ai)}
  let rr=slots.at("bib_entries",default:())
  if rr.len()>0 or slots.at("bibliography",default:none) not in (none,[],[ ]){
    block(width:100%,above:11.55pt,below:2.55pt,sticky:true,at("References",p:12pt,w:"bold"))
    block(width:100%,breakable:true,{
      set text(size:9pt,top-edge:9pt)
      set par(first-line-indent:0pt,leading:1.4pt,spacing:1.4pt)
      slots.at("bib_manual", default: none)
      if rr.len()>0{oni-bib-default(mode:"hanging",entries:rr,hanging-indent:14.15pt,leading:1.4pt,entry-spacing:1.4pt)}
    })
  }
  if has(slots.at("appendix",default:none)){slots.appendix}
}

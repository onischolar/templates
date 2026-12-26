#import "/__oni__/prelude.typ": latin-serif
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in ("",none,[],())
  let part=get("document_part",d:"preview")
  let blind=get("is_blind")==true
  let au=if blind{()}else{get("authors",d:())}
  let names=au.map(a=>if has(a.at("name_en",default:"")){a.name_en}else{a.name})
  let units(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name)).dedup(key:u=>u.name)
  let unit(u)=if has(u.at("name_en",default:"")){u.name_en}else{u.name}
  let lead=15.6pt
  let band(s)=block(width:100%,above:lead,below:lead,sticky:true,strong(s))
  let refs=slots.at("bib_entries",default:())
  let notes=slots.at("acknowledgements",default:none)
  let abs=slots.at("abstract",default:none)
  let keys=get("keywords_list",d:())
  let main=part in ("preview","main")
  let bios=get("author_biographies").split("\n")
  let fnd=get("funding_statement")
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:25.4mm,header:none,footer:none)
  set text(font:latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"en",region:"GB")
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set figure(placement:none,gap:6pt)
  show figure.where(kind:table):set figure(numbering:"I")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.caption:c=>block(sticky:c.kind == table,width:100%,[#if c.numbering!=none{[#c.supplement #c.counter.display(c.numbering). ]}#c.body])
  set table(stroke:(x:none,y:.45pt),inset:(x:6pt,y:4pt))
  set math.equation(numbering:"(1)",number-align:right)
  set footnote(numbering:"1")
  show footnote.entry:set par.line(numbering:none)
  let appendix=slots.at("appendix",default:none)
  if main{
    block(width:100%,sticky:true,strong(meta.title))
    for (i,a) in au.enumerate(){
      block(width:100%,above:lead,below:3pt,sticky:true,strong(names.at(i)))
      for u in units(a){unit(u);parbreak()}
      let em=a.at("email",default:"")
      if has(em){link("mailto:"+em,em.replace(regex("[@._/+:-]"),m=>m.text+str(sym.zws)));parbreak()}
    }
    if has(abs){band("Abstract");abs;parbreak()}
    if keys.len()>0{[#strong[Keywords:] #keys.join("; ")];parbreak()}
    let nomen=get("notation")
    if has(nomen){band("Notation");nomen;parbreak()}
    {
      set heading(numbering:none)
      show heading:k=>block(width:100%,above:lead,below:lead,sticky:true,if k.level==1{strong(k.body)}else{emph(k.body)})
      show ref:r=>context{
        let e=r.element
        if e!=none and e.func()==heading and e.numbering==none{link(e.location(),e.body)}else{r}
      }
      show figure:f=>context{
        let n=if f.numbering==none{[]}else{f.counter.display(f.numbering)}
        let c=if f.caption==none{[]}else{f.caption.body}
        [#metadata((is-table:(f.kind==table or f.body.func()==table), num:n, body:f.body, caption:c)) <ice-exhibit>]
      }
      show table:t=>[#metadata((is-table:true,num:[],body:t,caption:[])) <ice-exhibit>]
      set par(spacing:lead+6pt)
      slots.body
      if has(appendix){band("Appendix");appendix;parbreak()}
    }
    if refs.len()>0 or has(slots.at("bibliography",default:none)){
      band("References")
      (slots.at("bib_manual", default: none));if refs.len()>0{oni-bib-default(mode:"hanging",entries:refs,hanging-indent:24pt,leading:lead,entry-spacing:lead)}
    }
    context{
      let ns=query(<ice-exhibit>).filter(e=>has(e.value.caption))
      if ns.len()>0{
        band("Figures and tables caption list")
        for e in ns{
          let x=e.value
          let s=if x.is-table{[Table]}else{[Figure]}
          [#link(e.location(),[#s #x.num.]) #x.caption]
          parbreak()
        }
      }
    }
  }
  if part in ("figures","tables"){
    let b=slots.body
    let nn=if b.has("children"){b.children}else{(b,)}
    show figure:f=>if (part=="tables")== ((f.kind==table or f.body.func()==table)){
      if part=="figures" { show grid:g=>block(breakable:false,sticky:true,g); f } else {f}
    }else{[]}
    for x in nn{
      if x.has("child") or x.func()==figure{x;parbreak()}
      if x.func()==table and part=="tables"{x;parbreak()}
    }
  }
  if part=="preview"{
    context{
      let ns=query(<ice-exhibit>)
      for group in (false,true){
        let gg=ns.filter(n=>n.value.is-table==group)
        if gg.len()>0{
          pagebreak(weak:true)
          for e in gg{
            let x=e.value
            let cap=if group{[Table #x.num. #x.caption]}else{[Figure #x.num. #x.caption]}
            if group and has(x.caption){block(width:100%,sticky:true,cap)}
            if group { set figure.caption(position:top);x.body } else {
              show grid:g=>block(breakable:false,sticky:true,g)
              let pieces=x.body.fields().at("children",default:(x.body,))
              pieces.first()
              if has(x.caption){block(width:100%,cap)}
              if pieces.len()>1{set figure.caption(position:top);pieces.slice(1).join()}
            }
            parbreak()
          }
        }
      }
    }
  }
  if not blind and part in ("preview","author-details") and (bios.any(has) or has(notes) or has(fnd)){
    if main{pagebreak(weak:true)}
    band(meta.title)
    for (i,a) in au.enumerate(){
      let v=bios.at(i,default:"")
      if has(v){[#strong(names.at(i)): #v];parbreak()}
    }
    if has(notes) or has(fnd){
      band("Acknowledgements")
      if has(notes){notes;parbreak()}
      if has(fnd){fnd;parbreak()}
    }
  }
}

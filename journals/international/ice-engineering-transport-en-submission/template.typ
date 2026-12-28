#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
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
  set document(title:if has(meta.title){meta.title}else{"Manuscript"},author:names)
  set page(paper:"a4",margin:25.4mm,header:none,footer:none)
  set text(font:latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"en",region:"GB")
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set figure(placement:none,gap:6pt)
  show figure.where(kind:table):set figure(numbering:"I")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set text(size:10pt)
  show: oni-figures
  set table(stroke:(x:none,y:.45pt),inset:(x:6pt,y:4pt))
  set math.equation(numbering:"(1)",number-align:right)
  set footnote(numbering:"1")
  show footnote.entry:set par.line(numbering:none)
  let appendix=slots.at("appendix",default:none)
  let table-parts=slots.at("tables",default:none)
  let fig-parts=slots.at("figures",default:none)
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
      if part=="main" {
        show figure:f=>{
          let p=oni-parts(f)
          if p==none {f}
          else{
            block(width:100%,above:6pt,below:6pt,sticky:true,emph([Insert #p.number here. Not included in this submission — place it in #if f.kind==table{[Tables]}else{[Figures]} and export Document output → #if f.kind==table{[Separate tables]}else{[Proof of original figure artwork]}.]))
          }
        }
        set par(spacing:lead+6pt)
        slots.body
        if has(appendix){band("Appendix");appendix;parbreak()}
        if has(table-parts){table-parts;parbreak()}
        if has(fig-parts){fig-parts;parbreak()}
      }else{
        set par(spacing:lead+6pt)
        slots.body
        if has(appendix){band("Appendix");appendix;parbreak()}
        if has(table-parts){band("Separate tables");table-parts;parbreak()}
        if has(fig-parts){band("Separate figures");fig-parts;parbreak()}
      }
    }
    if refs.len()>0 or has(slots.at("bibliography",default:none)){
      band("References")
      (slots.at("bib_manual", default: none));if refs.len()>0{oni-bib-default(mode:"hanging",entries:refs,hanging-indent:24pt,leading:lead,entry-spacing:lead)}
    }
    context{
      let fs=query(figure).filter(f=>f.kind in (image,table) and f.caption!=none)
      if fs.len()>0{
        band("Figures and tables caption list")
        for f in fs{
          let n=numbering(f.numbering,..f.counter.at(f.location()))
          [#f.supplement #n. #f.caption.body]
          parbreak()
        }
      }
    }
  }
  if part in ("figures","tables"){
    if part=="tables" and has(table-parts){table-parts}
    else if part=="figures" and has(fig-parts){fig-parts}
    else{
      if part=="tables" {[No separate tables have been entered. Place the tables in the Tables section of your manuscript, then export this document again.]}
      else {[No separate figures have been entered. Place the figures in the Figures section of your manuscript, then export this document again.]}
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

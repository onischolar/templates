#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","review-copy")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(left:37.36mm,right:37.36mm,top:1in,bottom:1in),numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:(..n)=>if n.pos().len()==1{str(n.pos().first())+"."}else{n.pos().map(str).join(".")})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:23.6pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt)
  show table:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show:oni-figures
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:15.6pt,sticky:true,align(center,strong(t)))}
  let notice(en,zh,tw)=block(width:100%,above:6pt,below:6pt,text(style:"italic",if g("lang") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let graphic-alt(c, panel-caption:"")={
    if c==none{return ()}
    if c.func()==image{
      let value=c.at("alt",default:none)
      return (if value==panel-caption{none}else{value},)
    }
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    let local-caption=panel-caption
    if c.func()==align and c.has("body"){
      let values=c.body.at("children",default:())
      if values.any(v=>v.func()==image){
        let blocks=values.filter(v=>v.func()==block)
        if blocks.len()>0{local-caption=number-text(blocks.first().body).replace(regex("^\([a-z]\)\s*"),"")}
      }
    }
    children.map(x=>graphic-alt(x,panel-caption:local-caption)).flatten()
  }
  let alt-line(body,caption)={
    let values=graphic-alt(body)
    let cap=if caption==none{""}else{number-text(caption)}
    let missing(x)=x==none or x=="" or x==cap
    let supplied=values.filter(x=>not missing(x)).dedup()
    if supplied.len()>0{block([#strong[Alt text:] #supplied.join("; ")])}
    if values.len()==0 or values.any(missing){block([#strong[Alt text:] Add a description of this image for accessibility.])}
  }
  let appendix(material,online:false)={
    if not has(material){return}
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      if mode!="supplement" or i>0{pagebreak(weak:true)}
      let letter=numbering("A",i+1)
      let label-text=if online{[Online Appendix #letter]}else if cuts.len()>1{[Appendix #letter]}else{[Appendix]}
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{if cuts.len()<=1 and not online{[]}else{letter}}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:23.6pt,below:15.6pt,sticky:true,strong([#label-text#if h.body!=[Appendix]{[: #h.body]}]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  show figure.where(kind:image): f=>{f;alt-line(f.body,if f.caption==none{none}else{f.caption.body})}
  let author-note()={
    let keys=("author-note","funding","acknowledgements","conflicts","author-contributions","author-order")
    let titles=("Author note","Financial support","Acknowledgements","Disclosures","Author contributions","Author order")
    if keys.any(present) or g("funding_status")=="none" or g("conflict_status")=="none"{
      footnote(numbering:_=>text("*"),{
        for (i,k) in keys.enumerate(){if present(k){block([#strong(titles.at(i)): #s(k)])}}
        if not present("funding") and g("funding_status")=="none"{block([No financial support declared.])}
        if not present("conflicts") and g("conflict_status")=="none"{block([No relevant financial interests declared.])}
      })
      counter(footnote).update(0)
    }
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    for (i,a) in people.enumerate(){
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      block([#strong(a.name)#if units.len()>0{[: #units.join("; ")]}#for v in (a.at("email",default:""),a.at("orcid",default:""),a.at("address",default:""),a.at("present_address",default:"")){if has(v){[; #v]}}#if i==people.len()-1{author-note()}])
    }
    if people.len()==0{author-note()}
  }
  if mode=="supplement"{
    title(t:[Online appendices])
    appendix(s("supplement"),online:true)
    section("Reproducibility package note","reproducibility-note")
    refs()
  }else{
    title()
    identity()
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
    if has(g("jel_codes")){block([*JEL classifications:* #g("jel_codes")])}
    if present("body") or present("figures") or present("tables") {counter(heading).update(0)}
    s("body");s("figures");s("tables")
    if named{
      section("Data and code availability","data-availability")
      section("Ethics approval","ethics")
      section("AI disclosure","ai-declaration")
    }else{
      section("Data and code availability","data-availability-blind")
      section("Ethics approval","ethics-blind")
      section("AI disclosure","ai-declaration-blind")
      section("Financial disclosures","conflicts-blind")
    }
    appendix(s("appendix"))
    if present("supplement") or present("reproducibility-note"){
      if mode=="review-copy"{appendix(s("supplement"),online:true);section("Reproducibility package note","reproducibility-note")}
      else{notice("Online appendices and reproducibility materials are submitted separately.","在线附录及复现材料另交。","線上附錄及重現材料另交。")}
    }
    refs()
  }
}

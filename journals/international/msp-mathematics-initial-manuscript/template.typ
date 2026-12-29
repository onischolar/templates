#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none, "", [], [ ], ())
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let mode=g("document_part",d:"manuscript")
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom)
  set text(font:latin-serif,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:1em,all:false),leading:3pt,spacing:3pt,justify:false)
  set heading(numbering:"1.1.")
  show heading:set text(size:11pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:12pt,below:5pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt)
  set table(inset:4pt,align:left+top)
  show table.cell:set par(first-line-indent:0pt)
  show raw.where(block:true):oni-raw-block
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  let sec(t,k)=if has(s(k)){heading(numbering:none,t);s(k)}
  let title()=if has(meta.title){
    block(width:100%,above:10pt,below:12pt,sticky:true,align(center,text(size:16pt,weight:"bold",meta.title)))
    if named and people.len()>0{align(center,block(width:100%,below:12pt,people.map(a=>a.name).join(", ",last:" and ")))}
  }
  let identity()=if named{
    for a in people{
      let aff=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      let contact=(a.at("address",default:""),a.at("email",default:""),a.at("present_address",default:""),a.at("note",default:""),a.at("orcid",default:"")).filter(v=>has(v) and v not in aff)
      if aff.len()+contact.len()>0{
        block(width:100%,above:6pt,below:4pt,{
          set par(first-line-indent:0pt,leading:3pt)
          strong(a.name)
          for v in aff+contact{linebreak();v}
        })
      }
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:3pt,entry-spacing:3pt)}
    else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(supplement:[Appendix],numbering:"A.1.")
    s("appendix")
  }
  let notice(en,zh,tw)=block(width:100%,above:6pt,below:6pt,text(style:"italic",
    if g("lang") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  if mode=="supplement"{
    heading(numbering:none)[Supplementary material]
    title()
    set heading(numbering:"S1.1")
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    s("supplement")
    refs()
  }else{
    title()
    if has(s("abstract")){
      block(width:100%,above:8pt,below:8pt,{
        set par(first-line-indent:0pt)
        [#strong[Abstract.] #s("abstract")]
      })
    }
    if has(s("abstract-en")){
      block(width:100%,above:8pt,below:8pt,{
        set text(lang:"en")
        set par(first-line-indent:0pt)
        [#strong[Abstract (English).] #s("abstract-en")]
      })
    }
    if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join("; ")])}
    if has(g("msc")){block([#strong[Mathematics Subject Classification:] #g("msc")])}
    if has(s("body")){s("body")}
    appendix()
    if named{
      for (k,l) in (("acknowledgements","Acknowledgements"),("funding","Funding"),("author-contributions","Author contributions"),("data-availability","Data availability"),("conflicts","Competing interests"),("ai-declaration","AI declaration")){sec(l,k)}
    }else{
      sec("Data availability","data-availability-blind")
      sec("Competing interests","conflicts-blind")
    }
    if has(s("supplement")){
      if mode=="complete"{sec("Supplementary material","supplement")}
      else{notice("Supplementary material is supplied separately.","补充材料另行提交。","補充材料另行提交。")}
    }
    refs()
    identity()
  }
}

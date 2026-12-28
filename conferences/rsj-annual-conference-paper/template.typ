#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let local=meta.lang_code!="en"
  let people=if meta.is_blind{()}else{meta.authors}
  let units(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let jp-serif=("MS Mincho",)+latin-text+cjk-faces.ja.serif
  let jp-sans=("MS Gothic",)+latin-text+cjk-faces.ja.sans
  let roman=("Times New Roman",)+latin-serif
  let face=if local{jp-serif}else{roman}
  let heading-face=if local{jp-sans}else{("Arial",)+latin-sans}
  let presenter-number=g("presenter-index",d:"1")
  let presenter=if presenter-number.match(regex("^[1-9][0-9]*$"))!=none{int(presenter-number)-1}else{0}
  set document(title:meta.title,author:people.map(a=>a.name))

  let bilingual=g("letter-bilingual",d:false)==true
  let byline(english:false)={
    let authors=people.enumerate().filter(((i,a))=>not english or has(a.at("name_en",default:"")))
    authors.map(((i,a))=>{
      let nm=if english{a.name_en}else{a.name}
      let org=if english{units(a).map(u=>u.at("name_en",default:"")).filter(has).join("; ")}
        else{units(a).map(u=>u.name).join("・")}
      [#if i==presenter{if english or not local{[\*]}else{[○]}}#nm#if has(org){if english or not local{[ (#org)]}else{[ （#org）]}}]
    }).join(h(1em))
  }
  let en-title=g("title_en")
  let abs-mode=g("abstract-language",d:"auto")
  let a=s("abstract")
  let e=s("abstract-en")
  let abstract=if abs-mode=="english"{if has(e){e}else{a}}
    else if abs-mode=="japanese"{if has(a){a}else{e}}
    else if bilingual and has(e){e}else if has(a){a}else{e}
  let abs-en=has(e) and abstract==e or not local
  set page(paper:"a4",margin:(x:20mm,top:20mm,bottom:27mm),columns:2,numbering:none)
  set columns(gutter:5mm)
  set text(font:face,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:1em,all:true),leading:3pt,spacing:3pt,justify:true)
  let front={
    set par(first-line-indent:0pt,leading:4pt,spacing:0pt,justify:false)
    block(width:100%,below:6pt,align(center,text(font:if local{heading-face}else{roman},size:if local{18pt}else{12pt},weight:if local{"regular"}else{"bold"},meta.title)))
    if people.len()>0{block(width:100%,below:5pt,align(center,text(size:12pt,byline())))}
    if local and bilingual {
      if has(en-title){block(width:100%,below:5pt,align(center,text(font:roman,size:12pt,weight:"bold",en-title)))}
      if people.any(a=>has(a.at("name_en",default:""))){block(width:100%,below:5pt,align(center,text(font:roman,size:12pt,byline(english:true))))}
    }
    if has(abstract){
      block(width:100%,inset:(x:9mm),above:7pt,{
        set text(font:if abs-en{roman}else{face},size:10pt,lang:if abs-en{"en"}else{meta.lang_code})
        set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:true)
        abstract
      })
    }
  }
  place(top,scope:"parent",float:true,clearance:14pt,front)
  set heading(numbering:(..n)=>{let a=n.pos();if a.len()==1{numbering("1.",a.first())}else{numbering("1.1",..a)}})
  show heading:set text(font:heading-face,size:10pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false,leading:3pt)
  show heading:set block(width:100%,sticky:true,above:7pt,below:4pt)
  show heading.where(level:1):set text(size:11pt)
  set figure(gap:4pt)
  set figure.caption(separator:[ #h(.35em)])
  show figure.where(kind:image):set figure(supplement:if local and not bilingual{[図]}else{[Fig.]})
  show figure.where(kind:table):set figure(supplement:if local and not bilingual{[表]}else{[Table]})
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:3pt)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure:set block(above:7pt,below:7pt)
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:2pt)
  if has(s("body")){s("body")}
  if not meta.is_blind and has(s("acknowledgements")){
    heading(numbering:none,outlined:false,if local{[謝辞]}else{[Acknowledgments]})
    s("acknowledgements")
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1")
    s("appendix")
  }
  if has(s("bibliography")){
    heading(numbering:none,outlined:false,if local{[参 考 文 献]}else{[References]})
    render-bib(s("bibliography"),size:9pt,leading:3pt,entry-spacing:3pt,hanging-indent:12pt)
  }
}


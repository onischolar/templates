#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let en=g("paper_language",d:"tr")=="en"
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if en and has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:36.7pt,top:54pt,bottom:121.7pt),columns:2)
  set columns(gutter:18pt)
  set text(font:latin-serif,size:10pt,lang:if en{"en"}else{"tr"},top-edge:.85em,bottom-edge:-.15em)
  set par(justify:true,first-line-indent:(amount:14.4pt,all:true),leading:1pt,spacing:6pt)
  let nums(..a)={
    let n=a.pos()
    if n.len()==1{numbering("I.",n.last())}
    else if n.len()==2{numbering("A.",n.last())}
    else if n.len()==3{numbering("1)",n.last())}
    else{numbering("a)",n.last())}
  }
  set heading(numbering:nums)
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:8pt,below:4pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set text(size:10pt,weight:"regular")
  show heading.where(level:1):smallcaps
  show heading.where(level:2):set text(size:10pt,style:"italic",weight:"regular")
  show heading.where(level:3):set text(size:10pt,style:"italic",weight:"regular")
  set math.equation(numbering:"(1)")
  set figure(gap:4pt)
  show figure:set block(above:8pt,below:10pt)
  show figure.where(kind:image):set figure(supplement:if en{[Fig.]}else{[Şekil]})
  show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[Tablo]})
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:8pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:1pt,spacing:3pt)
  show figure.caption:set align(center)
  show table:set text(size:8pt)
  set table(inset:2pt)
  show table:set par(first-line-indent:0pt,leading:1pt,spacing:1pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1pt,spacing:2pt)
  let front={
    set par(first-line-indent:0pt,justify:false,leading:3.6pt,spacing:6pt)
    align(center,block({
      text(size:24pt,meta.title)
      if has(g("title_en")){block(above:6pt,text(size:24pt,g("title_en")))}
    }))
    if blind{block(above:18pt,below:22pt,align(center,text(size:11pt,style:"italic",if en{[Authors Hidden]}else{[Yazarlar Gizlenmiştir]})))}
    else if authors.len()>0{
      for group in authors.chunks(3){
        grid(columns:group.map(_=>1fr),column-gutter:8pt,row-gutter:4pt,..group.map(a=>align(center,block({
          set par(first-line-indent:0pt,leading:1pt,spacing:3pt)
          text(size:11pt,a.name)
          let vals=(a.at("department",default:""),units(a).join("; "),a.at("location",default:""),a.at("address",default:""),a.at("present_address",default:""),a.at("email",default:""),a.at("orcid",default:""),a.at("note",default:"")).filter(has)
          if vals.len()>0{linebreak();text(size:10pt,vals.join(linebreak()))}
        }))))
      }
      v(10pt)
    }
  }
  context place(top+left,scope:"parent",float:true,clearance:12pt,block(width:100%,front))
  let abstract(label,v,italic:false)=if has(v){block(above:6pt,below:6pt,{
    set text(size:9pt,weight:"bold",style:if italic{"italic"}else{"normal"})
    set par(first-line-indent:(amount:13.7pt,all:true),leading:1.35pt,spacing:2pt)
    [#emph(label)—#v]
  })}
  abstract([Özetçe],s("abstract"))
  if meta.keywords_list.len()>0{abstract([Anahtar Kelimeler],meta.keywords_list.join("; "),italic:true)}
  abstract([Abstract],s("abstract-en"))
  if meta.keywords_en_list.len()>0{abstract([Keywords],meta.keywords_en_list.join("; "),italic:true)}
  oni-run-in-headings(s("body"),levels:(3,4))
  s("figures");s("tables");s("figure-legends")
  if has(s("appendix")){
    heading(numbering:none,if en{[Appendix]}else{[Ek]})
    s("appendix")
  }
  let ack=s(if blind{"anonymous-acknowledgements"}else{"acknowledgements"})
  if blind or has(ack) or (not blind and (has(s("title-note")) or has(s("author-note")))){
    heading(numbering:none,if en{[Acknowledgments]}else{[Bilgilendirme]})
    if blind and not has(ack){if en{[Acknowledgments hidden.]}else{[Bilgilendirmeler gizlenmiştir.]}}
    if has(ack){ack}
    if not blind{s("title-note");s("author-note")}
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,if en{[References]}else{[Kaynaklar]})
    if has(s("bibliography")){render-bib(s("bibliography"),size:8pt,leading:1pt,entry-spacing:2pt)}else{s("bib_manual")}
  }
}

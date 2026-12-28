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

  let marks=g("author-marks").split(",")
  let marked(i)={
    let mark=marks.at(i,default:"")
    if mark in ("○","◎","☆","△"){mark}else if i==presenter{"○"}else{""}
  }
  let group=people.map(a=>units(a).map(u=>u.name).join("・")).dedup()
  let byline=group.map(org=>{
    let authors=people.enumerate().filter(((i,a))=>units(a).map(u=>u.name).join("・")==org)
    [#authors.map(((i,a))=>[#marked(i)#a.name]).join([，])#if has(org){[(#org)]}]
  }).join([　])
  let translated=people.filter(a=>has(a.at("name_en",default:"")))
  let enorg(a)=units(a).map(u=>u.at("name_en",default:"")).filter(has).join("; ")
  let engroups=translated.map(enorg).dedup()
  let enline=engroups.map(org=>{
    let names=translated.filter(a=>enorg(a)==org).map(a=>a.name_en).join(", ")
    [#names#if has(org){[ (#org)]}]
  }).join([; ])
  let en-title=if local{g("title_en")}else{""}
  let note-active=not meta.is_blind and local and (has(en-title) or has(enline))
  let note={
    set text(font:roman,lang:"en",size:11pt,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    line(length:100%,stroke:.45pt)
    v(3pt)
    [#super("*") #en-title#if has(en-title) and has(enline){[, by ]}#enline]
  }
  set page(paper:"a4",margin:(x:23mm,top:17mm,bottom:19mm),columns:2,numbering:none)
  set columns(gutter:7mm)
  set text(font:face,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:1em,all:true),leading:4.6pt,spacing:4.6pt,justify:true)
  let front={
    set par(first-line-indent:0pt,leading:4.4pt,spacing:0pt,justify:false)
    block(width:100%,below:18pt,align(center,text(size:14pt,[#meta.title#if note-active{super("*")}])))
    if people.len()>0{block(width:100%,align(center,text(size:12pt,byline)))}
  }
  place(top,scope:"parent",float:true,clearance:12pt,front)
  if note-active{
    context{
      if measure(note,width:164mm).height>130mm{
        block(width:100%,above:6pt,note)
      }else{
        place(bottom,scope:"parent",float:true,clearance:6pt,note)
      }
    }
  }
  set heading(numbering:"1.1")
  show heading:set text(font:heading-face,weight:"regular",size:11pt)
  show heading:set par(first-line-indent:0pt,justify:false,leading:4pt)
  show heading:set block(width:100%,sticky:true,above:7pt,below:4.6pt)
  show heading.where(level:1):set text(size:12pt)
  set figure(gap:4pt)
  set figure.caption(separator:[ ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:3pt)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure:set block(above:7pt,below:7pt)
  show table:set text(size:11pt)
  show table:set par(first-line-indent:0pt,leading:3pt)
  if has(s("body")){s("body")}
  if not meta.is_blind and has(s("acknowledgements")){
    {
      show heading.where(level:1):set text(size:11pt)
      heading(level:1,numbering:none,outlined:false,if local{[謝辞]}else{[Acknowledgments]})
    }
    s("acknowledgements")
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1")
    s("appendix")
  }
  if has(s("bibliography")){
    heading(level:2,numbering:none,outlined:false,if local{[参考文献]}else{[References]})
    render-bib(s("bibliography"),size:11pt,leading:4.6pt,entry-spacing:4.6pt,hanging-indent:16pt)
  }
}


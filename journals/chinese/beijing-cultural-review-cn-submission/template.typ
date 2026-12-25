#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults.with(continued: (i,last)=>if i>0 {block({[（续）];v(4pt)})},repeat-caption:true)
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[])
  let authors=if meta.is_blind{()}else{meta.authors}
  let note-mark(n)=numbering("[1]",n)
  let note-label(n)=label("bcr-endnote-"+str(n))
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:26mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
  set footnote(numbering:note-mark)
  set footnote.entry(separator:[],clearance:0pt,gap:0pt)
  show footnote.entry: _=>[]
  show footnote:f=>context {
    let n=counter(footnote).at(f.location()).first()
    super(link(note-label(n),note-mark(n)))
  }
  let line(c,face:zh-serif,size:12pt,weight:"regular",pos:left,above:5pt,below:5pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:face,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:pos==left)
      align(pos,c)
    })
  }
  line(meta.title,face:zh-strong,size:20pt,weight:"bold",pos:center,above:10pt,below:10pt,sticky:true)
  if has(m("subtitle")){line([——#m("subtitle")],size:14pt,pos:center,sticky:true)}
  if authors.len()>0{
    line(authors.map(a=>a.name).join("　"),face:zh-serif,size:12pt,pos:center,below:12pt,sticky:true)
  }
  if has(s("abstract")){
    line([#text(font:zh-strong,weight:"bold")[摘　要：]#s("abstract")],face:zh-kai,size:11pt)
  }
  if meta.keywords_list.len()>0{
    line([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("　")],face:zh-kai,size:11pt,below:12pt)
  }
  set heading(numbering:none)
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:8pt,below:8pt,sticky:true)
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set text(size:10.5pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    align(if c.position==bottom{left}else{center},c)
    if c.position==top{v(4pt)}
  })
  set table(align:(x,y)=>if y==0{center+top}else{left+top})
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  s("body")
  if has(s("appendix")){heading(numbering:none)[附录];s("appendix")}
  if has(s("figures")){s("figures")}
  if has(s("tables")){s("tables")}

  context {
    let notes=query(footnote)
    let manual=s("bib_manual")
    if notes.len()>0 or has(manual) or has(s("notes")) or (not meta.is_blind and has(m("funding"))){
      rect(width:100%,height:.5pt,fill:black,stroke:none)
      line([注释：],face:zh-strong,size:11pt,weight:"bold",above:10pt,sticky:true)
      if not meta.is_blind and has(m("funding")){line([#text("*") #m("funding")],face:zh-kai,size:10.5pt)}
      set text(font:zh-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,hanging-indent:1.5em,leading:5pt,spacing:5pt,justify:false)
      for f in notes{
        let n=counter(footnote).at(f.location()).first()
        [#note-mark(n)#note-label(n) #f.body]
        parbreak()
      }
      if has(s("notes")){s("notes")}
      if has(manual){manual}
    }
  }
  if not meta.is_blind and has(s("acknowledgements")){line(s("acknowledgements"),face:zh-kai,size:10.5pt)}
  if authors.len()>0{
    let units=authors.map(a=>a.at("affiliation_list",default:()).map(u=>u.name).filter(has)).flatten().dedup()
    if units.len()>0{line([作者单位：#units.join("；")],face:zh-kai,size:10.5pt)}
    if has(m("author_bio")){line([作者简介：#m("author_bio")],face:zh-kai,size:10.5pt)}
    if has(m("contact")){line([联系方式：#m("contact")],face:zh-kai,size:10.5pt)}
    for a in authors{if has(a.at("email",default:"")){line([#a.name：#a.email],size:10.5pt)}}
  }
  if has(m("title_en")){line(m("title_en"),face:latin-serif,size:14pt,weight:"bold",pos:center,sticky:true)}
  if has(s("abstract-en")){line([#strong[Abstract:] #s("abstract-en")],face:latin-serif,size:11pt)}
  if meta.keywords_en_list.len()>0{line([#strong[Keywords:] #meta.keywords_en_list.join("; ")],face:latin-serif,size:11pt)}
}

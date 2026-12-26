#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let title=meta.at("title",default:"")
  set document(title:if title in (none,"",[]){"C-19 / F-19-1 研究成果報告書"}else{title},author:())
  set page(paper:"a4",margin:(x:30mm,y:15mm))
  set text(font:zh-serif,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:8pt,spacing:8pt,first-line-indent:0pt)
  set heading(numbering:(..nums)=>{let p=nums.pos();if p.len()==1{numbering("(1)",p.first())}else if p.len()==2{numbering("①",p.last())}else{numbering("1.1",..p)}})
  show heading:set text(font:zh-serif,size:10pt,weight:"bold")
  show heading:set block(above:8pt,below:5pt,sticky:true)
  set figure(gap:7pt)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(leading:3pt,spacing:3pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(leading:3pt,spacing:3pt)
  block(above:0pt,below:10pt,text(weight:"bold",[様　式　Ｃ－１９、Ｆ－１９－１（共通）]))
  let sections=(( [１．研究開始当初の背景],"background"),([２．研究の目的],"objectives"),([３．研究の方法],"methods"),([４．研究成果],"body"))
  for (name,key) in sections{
    block(above:9pt,below:5pt,sticky:true,text(weight:"bold",name))
    s(key)
  }
  if s("bibliography") not in (none,[],[ ]) or s("bib_manual") not in (none,[],[ ]) or slots.at("bib_entries",default:()).len()>0{
    render-bib(slots.bibliography,size:10pt,leading:5pt,entry-spacing:5pt)
  }
}

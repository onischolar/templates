#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      set block(above: step, below: step);it
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
 show:oni-academic-defaults
 let names=if meta.is_blind {()}else{meta.authors.map(a=>a.name)}
 let raw-id=meta.at("student_id",default:none)
 let sid=if meta.is_blind or raw-id==none {""}else{str(raw-id)}
 let fonts=(..latin-serif,..zh-serif).dedup()
 let tx(x,s:12pt)=text(font:fonts,size:s,top-edge:s,bottom-edge:0pt,[#x])
 let td(x,h:31.7pt)=grid(columns:(1fr,0pt),align:center+horizon,tx(x),box(width:0pt,height:h))
 let ttl(it)=text(font:zh-sans,weight:"regular",size:16pt,top-edge:16pt,bottom-edge:0pt,it)
 set document(title:meta.title,author:names)
 set page(paper:"a4",margin:(x:83.5pt,top:72pt,bottom:72pt),header:none,footer:none,numbering:none)
 set text(font:fonts,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
 set par(first-line-indent:0pt,leading:3.6pt,spacing:3.6pt)
 v(9pt)
 block(width:100%,above:0pt,below:0pt,align(center,ttl([南京航空航天大学])))
 v(15.2pt)
 block(width:100%,above:0pt,below:0pt,align(center,ttl([本科毕业设计（论文）开题答辩记录表])))
 v(37.7pt)
 let st=.5pt
 block(above:0pt,below:0pt,width:100%,breakable:false,table(columns:(77.4pt,135pt,65pt,1fr),stroke:st,inset:(x:5.4pt,top:0pt,bottom:6pt),align:center+horizon,
  td([学生姓名]),tx(names.join("、")),tx([学号]),tx(sid),
  td([题　　目]),table.cell(colspan:3,tx(meta.title)),
 ))
 set heading(numbering:"1.1")
 set math.equation(numbering:"(1)")
 show raw.where(block:true):oni-raw-block
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):set figure(supplement:[图])
 block(width:100%,above:0pt,below:0pt,breakable:true,table(columns:(1fr,),stroke:st,inset:0pt,align:left+top,
  table.hline(y:0,stroke:none),
  table.cell(breakable:true,block(width:100%,above:0pt,below:0pt,breakable:true)[
   #pad(top:10.1pt,x:5.4pt)[
    #block(above:0pt,below:0pt,sticky:true,text(tracking:1.6pt,tx([开题答辩记录（教师提问与学生回答情况）])))
    #{
     set par(spacing: 7.6pt)
     set block(spacing: 8pt)
     slots.body
    }
    #if (slots.at("bibliography",default:none) not in (none,[],[ ])) {block(sticky:true,[参考文献]);({render-bib((slots.at("bib_manual", default: none)), leading:3.6pt, entry-spacing:3.6pt);if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:3.6pt,entry-spacing:3.6pt)}})}
    #if "appendix" in slots {
     set par(spacing: 7.6pt)
     set block(spacing: 8pt)
     slots.appendix
    }
   ]
   #v(1fr)
   #block(width:100%,above:0pt,below:0pt,breakable:false,table(columns:(77.4pt,1fr),stroke:st,inset:(x:0pt,top:0pt,bottom:6pt),align:center+horizon,
    table.vline(x:0,stroke:none),table.vline(x:2,stroke:none),table.hline(y:1,stroke:none),
    table.cell(align:center+horizon,block(above:0pt,below:0pt)[#v(3.5pt)#tx([开题答辩组])#v(3.6pt)#tx([组长签名])#v(3.5pt)]),
    table.cell(align:left+horizon,pad(left:190.4pt,tx([年　月　日]))),
   ))
  ]),
 ))
}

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
  let m(k,d:"")=meta.at(k,default:d)
  let blind=m("is_blind",d:false)==true
  let role(k)=if not blind{m(k)}
  let names=if blind{()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(n=>n!="")}
  let entries=slots.at("bib_entries",default:())
  let title=[课程设计答辩记录表]
  let body=slots.at("body",default:[])
  let extra=slots.at("appendix",default:[])
  set document(title:title)
  set text(font:(..zh-serif,..latin-serif).dedup(),lang:"zh",size:15pt,top-edge:15pt,bottom-edge:0pt,overhang:false)
  set par(justify:false,leading:6pt,spacing:6pt)
  show raw.where(block:true):oni-raw-block
  set page(paper:"a4",margin:(top:70pt,bottom:79pt,left:60.95pt,right:66.53pt),header:none,footer:none)
  block(width:100%,above:0pt,below:15.74pt,sticky:true,
    align(center,move(dx:2.79pt,text(title,font:(..zh-sans,..latin-sans).dedup(),size:18pt,weight:"bold",top-edge:18pt))))
  let mid(x)=align(center+horizon,[#box(width:0pt,height:20.9pt,baseline:2.95pt)#x])
  table(
    columns:(92.15pt,125.2pt,84.2pt,10.3pt,77.95pt,1fr),
    stroke:.48pt,
    inset:(left:5.4pt,right:5.4pt,top:5.4pt,bottom:5.4pt),
    align:left+horizon,
    mid([课程代码]),m("course_code"),mid([课程名称]),table.cell(colspan:3,m("course_name")),
    mid([课题名称]),table.cell(colspan:5,m("title")),
    mid([班级]),table.cell(colspan:3,role("class_name")),mid([指导老师]),role("supervisor"),
    mid([课题组成员]),table.cell(colspan:3,names.join("、")),mid([答辩日期]),role("defense_date"),
    table.cell(colspan:6,align:left+top,breakable:true,[
      #set text(size:14pt,top-edge:14pt)
      #text(weight:"bold")[答辩记录]
      #parbreak()
      #let record=[
        #body
        #if extra!=[]{extra}
        #if slots.at("bibliography",default:none) not in (none,[]) { parbreak(); [参考文献]; parbreak(); {set par(first-line-indent:0pt,leading:6pt,spacing:6pt);(slots.at("bib_manual", default: none))};if entries.len()>0{oni-bib-default(mode:"hanging",entries:entries,leading:6pt,entry-spacing:6pt)} }
      ]
      #layout(size => context {
        let used=measure(record,width:size.width).height
        record
        if used < 500.1pt {v(500.1pt-used)}
      })
    ])
  )
}

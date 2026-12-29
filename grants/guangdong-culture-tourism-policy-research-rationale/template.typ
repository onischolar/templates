#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let sl(k) = slots.at(k,default:[])
  let has(v) = v != none and v != [] and v != [ ] and v != ""
  let keys = ("research-context","body","outcomes","previous-results","bibliography")
  let names = ("研究背景和意义","研究内容、基本思路和方法","预期成果","前期研究成果","主要参考文献")
  let blank = not keys.any(k => has(sl(k)))
  set document(title:meta.title,author:())
  set page(paper:"a4",margin:(left:86pt,right:63.8pt,top:72pt,bottom:72pt),
    foreground:pdf.artifact(place(top+left,dx:361.3pt,dy:781.1pt,context text(font:latin-sans,size:9pt,top-edge:9pt,bottom-edge:0pt)[— #counter(page).display("1") —])))
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(leading:8pt,spacing:8pt,justify:true)
  set heading(numbering:"1.1")
  show heading: set text(size:12pt,font:zh-sans)
  show heading: set block(above:8pt,below:8pt,sticky:true)
  show figure.where(kind:image): it => context {
    let line = text.size + par.leading
    if it.placement == none {block(above:line,below:line,it)}
    else {set place(clearance:calc.max(line.to-absolute(),place.clearance.to-absolute()));it}
  }
  block(width:100%,height:56.2pt,above:0pt,below:0pt,sticky:true,
    pad(left:4.1pt,top:5.9pt,text(font:zh-sans,size:16pt,top-edge:16pt)[附件 #text(font:latin-serif)[3]]))
  block(width:100%,height:32.3pt,above:0pt,below:0pt,sticky:true,
    align(center,move(dx:-11.1pt,text(font:zh-serif,size:22pt,top-edge:22pt,weight:"bold")[广东省文化和旅游政策研究课题论证活页])))
  block(width:100%,height:32.95pt,above:0pt,below:0pt,sticky:true,
    align(center,move(dx:-1.9pt,text(font:zh-kai,size:16pt,top-edge:16pt)[（2026 年度）])))
  let tags(a,b) = block(height:52.9pt,above:0pt,below:0pt,pad(top:2.8pt,[
    #set par(leading:15.2pt,spacing:15.2pt)
    #a#linebreak()#b
  ]))
  block(width:100%,above:0pt,below:0pt,breakable:false,sticky:true,[
    #set text(font:zh-fangsong,size:16pt,top-edge:16pt)
    #table(columns:(71.4pt,1fr),rows:auto,inset:(x:5.4pt,y:5pt),stroke:.5pt,
      align:(center+horizon,left+horizon),
      tags([选题方],[向]), meta.at("topic_direction",default:""),
      tags([课题名],[称]), meta.title)
  ])
  let note-line(v) = block(width:100%,height:31.2pt,above:0pt,below:0pt,text(size:10.5pt,top-edge:10.5pt,v))
  let guidance = [
    #note-line([填写内容：1.课题研究背景和意义。2.研究的主要内容、基本思路（技术路线）和方法、重点])
    #note-line([难点、主要观点及创新之处。3.预期成果。4.课题负责人与所申报课题相关的前期研究成果。])
    #note-line([5.主要参考文献。限 4000 字以内。])
    #note-line(strong[（本表须单独装订，提交纸质件一式五份，版面、内容中不得出现任何与课题负责人、课题组])
    #note-line(strong[成员及所在单位相关信息，亦不能作出任何可供识别个人和单位信息的符号标记。）])
  ]
  block(width:100%,height:if blank {430.5pt}else{auto},above:0pt,below:0pt,breakable:not blank,
    stroke:(left:.5pt,right:.5pt,bottom:.5pt),inset:(x:5.4pt,top:if blank {11.15pt}else{8pt},bottom:8pt),[
      #if not blank {
        for (i,k) in keys.enumerate() {
          let val=sl(k)
          block(above:0pt,below:8pt,sticky:has(val),strong(str(i+1)+". "+names.at(i)))
          if has(val) {
            if k=="bibliography" {render-bib(val)} else {val}
          }
        }
        v(11.15pt)
      }
      #guidance
    ])
}

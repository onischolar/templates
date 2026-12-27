#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  show std.heading: set text(size:12pt)
  let get(k)=slots.at(k,default:[])
  let has(k)=get(k) not in (none,[],[ ],"") and measure(block(width:432pt,get(k))).height > .1pt
  let refs=slots.at("bib_entries",default:()).len()>0
  let keys=("rationale","body","innovation","value","prior-results","bibliography","team")
  let blank=not refs and not keys.any(k=>has(k))
  let title=meta.at("title",default:"")
  let name="“习近平在厦门”系列理论研究第五批专项课题论证活页"
  let song=latin-serif.slice(0,2)+zh-serif
  let face=latin-serif.slice(0,2)+zh-sans
  let fs=latin-serif.slice(0,2)+zh-fangsong
  set document(title:if title in (none,""){name}else{title},author:())
  set page(paper:"a4",margin:(left:76.2pt,right:76.1pt,top:72pt,bottom:72pt),header:none,footer:none,
    foreground:place(top+left,dy:780.3pt,block(width:210mm,context align(center,text(font:latin-serif,size:9pt,top-edge:9pt,bottom-edge:0pt,counter(page).display("1"))))))
  set text(font:song,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt,fill:black)
  set par(leading:6pt,spacing:6pt,justify:false,first-line-indent:0pt)
  set table(align:left+top)
  show heading:set block(sticky:true,above:6pt,below:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>context {
    show figure.caption:c=>block(sticky:true,breakable:false,c)
    if it.placement==none and measure(block(width:432pt,it)).height <= 180pt {block(breakable:false,it)}else{it}
  }
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  block(width:100%,height:34pt,above:0pt,below:0pt,pad(left:13.7pt,top:2pt,[#text(font:latin-serif,size:15pt,top-edge:15pt)[NO:]#box(baseline:-2pt,line(length:40.3pt,stroke:.8pt))]))
  block(width:100%,height:32pt,above:0pt,below:0pt,align(center,text(size:16pt,top-edge:16pt,tracking:.66pt,weight:"bold",name)))
  block(width:100%,above:0pt,below:0pt,sticky:true,inset:(left:13.7pt,right:13.7pt,top:0pt,bottom:11.85pt),text(font:fs,size:16pt,top-edge:16pt,weight:"bold")[课题名称：#if title!=none{title}])
  let heading-line(i,label)=text(font:face,weight:"bold")[#(str(i)+".")#label]
  let note1=[注：厦门市社会科学调研课题项目为匿名评审，只体现课题负责人的成果名称、成果形式，#underline(offset:1.5pt)[#strong[不体现]姓名、单位、期刊名称、期数，课题负责人的相关著作不列入参考文献，不得直接或间接地体现课题负责人的信息，否则直接取消申报资格。]]
  let note2=[注：#underline(offset:1.5pt)[#strong[不体现]课题负责人及成员的姓名、单位、期刊名称、期数，课题负责人的相关著作不列入参考文献，不得直接或间接地体现课题负责人及成员的信息，否则直接取消申报资格。]]
  let proposal={
    if blank {
      let items=("本课题国内外研究现状述评、选题意义和价值。","本课题的研究框架：主要内容（具体写到二级标题的内容）、重点难点、主要观点、基本思路和研究方法。","本课题的创新之处。","实际应用价值：预期本课题提出哪些具体的、可操作的意见和建议，将对厦门相关工作起到前瞻的、可行的、具体的、积极的作用？","课题第一负责人、课题第二负责人的职称、研究方向以及近年来的前期相关研究成果，主要参考文献（两类限填20项）。","课题组成员人数、职称、研究方向及主要的相关研究成果。")
      for (i,label) in items.enumerate(){
        par(first-line-indent:(amount:21pt,all:true),heading-line(i+1,label))
        if i==4 {par(first-line-indent:(amount:21pt,all:true),note1)}
        if i==5 {par(first-line-indent:(amount:21pt,all:true),note2)}
      }
    } else {
      for (i,(k,label)) in (("rationale","研究综述、选题意义和价值"),("body","研究框架"),("innovation","创新之处"),("value","实际应用价值"),("prior-results","第一、第二负责人职称、研究方向、前期成果及参考文献"),("team","课题组成员人数、职称、研究方向及相关成果")).enumerate(){
        let present=has(k) or i==4 and (refs or has("bibliography"))
        block(width:100%,above:6pt,below:6pt,sticky:present,pad(left:21pt,heading-line(i+1,label)))
        if has(k){get(k)}
        if i==4 and (refs or has("bibliography")){
          block(above:6pt,below:6pt,sticky:true,text(weight:"bold")[参考文献])
          render-bib(get("bibliography"),size:12pt,leading:6pt,entry-spacing:6pt)
        }
      }
    }
    block(width:100%,above:if blank{25.6pt}else{12pt},below:0pt,breakable:false,{
      set text(size:10.5pt,top-edge:10.5pt)
      set par(leading:7.5pt,spacing:7.5pt)
      [#strong[注意]：1.活页上方代码框申请人不填。]
      par[#h(31.5pt)2.可另附页进行说明。]
      par[#h(5.2pt)#text(font:latin-serif,"*" * 78)]
    })
  }
  block(width:100%,height:if blank{596.5pt}else{auto},above:0pt,below:0pt,breakable:not blank,inset:(left:5.45pt,right:5.3pt,top:0pt,bottom:7pt),stroke:.5pt,proposal)
  if blank {pagebreak(weak:true);block(width:100%,height:663.5pt,above:0pt,below:0pt,stroke:.5pt,[])}
}

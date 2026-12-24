#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  let W=447.3pt
  let song=latin-serif.slice(0,2)+zh-serif
  let hei=latin-serif.slice(0,2)+zh-sans
  let kai=latin-serif.slice(0,2)+zh-kai
  let val(k)=meta.at(k,default:"")
  let get(k)=slots.at(k,default:[])
  let title=val("title")
  let has(v)=v not in ([],none,"") and measure(block(width:W - 10.8pt,v)).height>.1pt
  let refs=(slots.at("bibliography", default: none) not in (none, [], [ ]))
  let keys=("rationale","body","prior-results")
  let filled=keys.any(k=>has(get(k))) or refs
  set document(title:if title in (none,""){"辽宁省财政科研基金课题设计论证活页"}else{title},author:())
  set page(paper:"a4",margin:(top:85.05pt,bottom:78pt,left:74pt,right:74pt),header:none,footer:none)
  set text(font:song,size:10.5pt,fill:black,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:20.7pt,spacing:20.7pt,justify:false)
  set table(align:left+top)
  show heading:set text(font:hei,size:10.5pt)
  show heading:set block(sticky:true,above:10.5pt,below:10.5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>{show figure.caption:cap=>block(sticky:true,breakable:false,cap);it}
  show figure.where(kind:image):it=>context{let gap=text.size+par.leading;if it.placement==none{block(above:gap,below:gap,it)}else{set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}}
  place(top+left,dx:11.2pt,dy:5.5pt,text(font:hei,size:15pt)[附件3])
  let middle(h,w,b)=block(width:w,height:h,above:0pt,below:0pt,align(center+horizon,b))
  let idbox(a,b,k)=table(columns:(a,b),inset:0pt,stroke:.75pt,align:center+horizon,
    middle(32.2pt,a,if k=="project_no"{[项目序号]}else{[登记号]}),
    table.cell(inset:(x:4pt,y:3pt),layout(size=>middle(calc.max(26.2pt,measure(block(width:size.width,if val(k)==none{[]}else{val(k)})).height),size.width,if val(k)==none{[]}else{val(k)}))))
  place(top+left,dx:.5pt,dy:59.25pt,idbox(54.35pt,88.5pt,"register_no"))
  place(top+right,dx:-.5pt,dy:59.25pt,idbox(54pt,105.5pt,"project_no"))
  place(top+left,dy:145.2pt,block(width:W,above:0pt,below:0pt,align(center,text(font:hei,size:16pt)[申请书《课题设计论证》活页])))
  v(227.6pt)
  let label-title=block(width:W - 22.4pt,above:0pt,below:0pt,{
    set text(font:kai,size:16pt)
    set par(leading:4pt,spacing:4pt)
    [课题名称：#if title in (none,""){line(length:16pt,stroke:.55pt)}else{underline(offset:2pt,stroke:.55pt,title)}]
  })
  pad(left:11.2pt,label-title)
  v(calc.max(27pt,280pt - 227.6pt - measure(label-title).height))
  v(12.55pt)
  let guide=[(1)选题意义和价值；(2)本课题研究的基本思路、主要内容和创新之处；(3)课题负责人近年来#linebreak()的前期相关研究成果，主要参考文献。]
  block(width:W,height:if filled{auto}else{359.25pt},above:0pt,below:0pt,breakable:filled,
    inset:(left:5.4pt,right:5.4pt,top:8.5pt,bottom:8pt),stroke:.5pt,{
      guide
      if filled {
        parbreak()
        for k in keys {
          if has(get(k)){get(k);parbreak()}
        }
        if refs {
          heading([参考文献],level:2,numbering:none,outlined:false)
          render-bib(get("bibliography"),size:10.5pt,leading:20.7pt)
        }
      }
    })
  v(7.5pt)
  pad(left:11.2pt,block(above:0pt,below:0pt,breakable:false,
    [※文字表述中不得直接或间接透露申请人相关背景材料，字数限5000字以内。]))
}

#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  let W=504pt
  let song=latin-serif.slice(0,2)+zh-serif
  let hei=latin-serif.slice(0,2)+zh-sans
  let kai=latin-serif.slice(0,2)+zh-kai
  let val(k)=meta.at(k,default:"")
  let title=val("title")
  let get(k)=slots.at(k,default:[])
  let has(k)=if k=="bibliography"{(slots.at("bibliography", default: none) not in (none, [], [ ]))}else{get(k) not in ([],none) and measure(block(width:W - 11pt,get(k))).height>.1pt}
  let filled=("rationale","body","research-basis","bibliography").any(has)
  set document(title:if title in (none,""){"体育文化决策咨询研究项目论证活页"}else{title},author:())
  set page(paper:"a4",margin:(left:45.7pt,right:45.6pt,top:72.5pt,bottom:70pt),header:none,
    footer:context place(top+left,dx:249.8pt,dy:8.6pt,text(font:latin-serif,size:9pt,counter(page).display("1"))))
  set text(font:song,size:12pt,lang:"zh",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
  set table(align:left+top)
  show heading:set text(font:hei,size:12pt)
  show heading:set block(sticky:true,above:8pt,below:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>{show figure.caption:cap=>block(sticky:true,breakable:false,cap);it}
  show figure.where(kind:image):it=>context{let gap=text.size+par.leading;if it.placement==none{block(above:gap,below:gap,it)}else{set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}}
  let choice=("key":"重点项目","general":"一般项目").at(if val("project_category")==none{""}else{val("project_category")},default:"")
  let id(a,b,label,v)=table(columns:(a,b),stroke:.75pt,inset:0pt,align:center+horizon,
    block(width:100%,height:32.2pt,above:0pt,below:0pt,align(center+horizon,text(size:10.5pt,label))),
    table.cell(align:center+horizon,inset:(x:3pt,y:2pt),{set text(size:10.5pt);set par(leading:3pt,spacing:3pt);if v!=none{v}}))
  place(top+left,dx:28.8pt,id(70.8pt,81pt,[指南编号],val("guide_no")))
  place(top+right,dx:-28.9pt,id(63pt,87.5pt,[项目类别],choice))
  place(top+left,dy:60.8pt,block(width:W,above:0pt,below:0pt,align(center,
    text(font:song,size:18pt,weight:"bold")[体育文化决策咨询研究项目论证活页])))
  v(95.4pt)
  let name={set text(font:hei,size:14pt);set par(leading:5pt,spacing:5pt);[项目名称：#if title!=none{title}]}
  let name-h=calc.max(34.1pt,measure(block(width:W - 11pt,name)).height+10pt)
  block(width:W,height:name-h,above:0pt,below:0pt,stroke:.5pt,inset:(x:5.5pt),align(left+horizon,name))
  let rows=(
    ([一、\[研究现状及研究意义\]], [对国内外研究状况及已有相关代表性成果作出科学、客观的分析评价，结合体育文化发展实际需求及当前须解决的关键性问题等，阐明本项目研究独到的应用价值。],"rationale"),
    ([二、\[研究的主要框架和内容\]], [项目研究的总体框架、重点难点、创新之处，研究思路、研究方法和主要目标等。],"body"),
    ([三、\[研究基础\]], [申请人前期相关研究成果、项目研究的组织及保障机制等。],"research-basis"),
  )
  block(width:W,height:if filled{auto}else{450pt},above:0pt,below:0pt,breakable:filled,
    stroke:(left:.5pt,right:.5pt,bottom:.5pt),inset:(x:5.5pt,top:15.1pt,bottom:7pt),{
      for (i,(h,t,k)) in rows.enumerate() {
        if has(k){
          heading(h,level:1,numbering:none,outlined:false)
          get(k);parbreak()
        } else {
          block(width:W - 11pt,above:0pt,below:0pt,{
            set par(leading:30.1pt,spacing:30.1pt)
            [#strong(h) #t]
          })
          if i < 2 {v(if i==0{34.7pt}else{30.1pt})}
        }
      }
      if has("bibliography"){
        heading([参考文献],level:2,numbering:none,outlined:false)
        render-bib(get("bibliography"),size:12pt,leading:8pt)
      }
    })
  v(3.4pt)
  block(width:W,above:0pt,below:0pt,breakable:false,{
    set text(font:kai,size:10.5pt)
    set par(leading:8.8pt,spacing:8.8pt)
    pad(left:18.9pt,right:25pt,[说明： 1.活页文字表述中不得直接或间接透露个人信息或相关背景资料，否则取消参评资格。])
    pad(left:44.4pt,right:25pt,{
      h(10.5pt);[2.活页文字总体不超过5000字。];parbreak()
      h(10.5pt);[3.项目名称要与《申报书》一致，一般不加副标题。前期相关代表性研究成果限报5项，只填成果名称、成果形式（如论文、专著、研究报告等）、作者排序、是否核心期刊等，不得填写作者姓名、单位、刊物或出版社名称、发表时间或刊期等。与本项目无关的成果不能作为前期成果填写。]
    })
  })
}

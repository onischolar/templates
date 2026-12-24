#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  set document(title: meta.title, author: ())
  set page(paper:"a4",margin:(top:72.25pt,bottom:62.5pt,left:81pt,right:64.3pt),numbering:none)
  set text(font:latin-serif+zh-serif,lang:"zh",size:14pt,top-edge:14pt,bottom-edge:0pt)
  set par(leading:7pt,spacing:7pt,first-line-indent:0pt)
  let part(k)=slots.at(k,default:[])
  let has(x)=x!=none and x!=[] and x!=[ ] and x!=""
  let discipline=meta.at("discipline",default:"")
  let english=meta.at("book_title_en",default:"")
  let active=("book-contents","research-methods","body","innovation-impact").any(k=>has(part(k))) or (slots.at("bibliography", default: none) not in (none, [], [ ])) or has(english)
  let title-style(font-size, body)=text(font:zh-sans,size:font-size,weight:"bold",top-edge:font-size,body)
  let pos(d,body)=place(top+left,dy:d - 72.25pt,body)
  let header=table(columns:(63pt,102.6pt),rows:31.2pt,inset:1pt,
    stroke:.75pt,align:center+horizon,
    text(font:zh-sans,size:10.5pt,top-edge:10.5pt)[编号],[])
  let note(after-indent,body)=block(width:100%,inset:(left:after-indent),above:0pt,below:0pt,body)
  pos(72.6pt,place(top+left,dx:240.1pt,header))
  context {
    let title-row = note(9.1pt,[#title-style(16pt,"申报成果名称：") #if has(meta.title) {meta.title}])
    let extra = calc.max(0pt,measure(title-row,width:450pt).height - 22pt)
    pos(171.6pt - extra,block(width:100%,align(center,title-style(24pt,"《国家哲学社会科学成果文库》"))))
    pos(218.4pt - extra,block(width:100%,align(center,title-style(24pt,"成果概要活页"))))
    pos(263.2pt - extra,title-row)
  }
  pos(294.4pt,note(9.1pt,[#title-style(16pt,"一级学科：") #discipline]))
  pos(321.85pt,block(width:100%,height:457.5pt,stroke:.5pt))
  {
    set text(font:zh-sans+latin-sans,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
    set par(leading:21.05pt,spacing:21.05pt)
    pos(328.7pt,note(14.9pt,strong[主要内容与要求提示：]))
    pos(351.75pt,note(26.5pt,[1．本活页为申报必需材料，供评审及宣传推广使用。]))
    pos(384.8pt,note(26.5pt,[2．内容包括：]))
    for (i,n) in (
      "成果名称、全书目录；","成果研究的目的、意义及所使用的研究方法（略写）；",
      "成果的主要内容、重要观点或对策建议（详写）；",
      "成果的学术创新和价值及社会影响和效益（详写）；","主要参考文献；","英文版著作名称。"
    ).enumerate() {
      pos(417.85pt + i * 33.05pt,note(11.5pt,[（#(i+1)）#n]))
    }
    pos(616.15pt,note(5.5pt,[
       #h(21pt)3．成果内容介绍（上述第2条第2、3、4项）共5千至1万字，不得直接或间接透露       申报人或合著者姓名、单位等个人信息或项目信息及相关背景材料，否则将直接取消       申报资格。
    ]))
    pos(715.3pt,note(26.5pt,[4．四号宋体填写，1.5倍行距；A4纸打印，左侧装订，一式1份。]))
    pos(748.35pt,note(16.25pt,[5．本页上方编号栏不用填写。]))
  }
  pagebreak()
  if active {
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image): item => context {
      let gap=text.size+par.leading
      if item.placement==none {block(above:gap,below:gap,item)}
      else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));item}
    }
    let section(k,label)=if has(part(k)) {
      block(sticky:true,above:7pt,below:7pt,strong(label))
      part(k)
    }
    block(width:100%,breakable:true,stroke:.5pt,inset:(x:5.5pt,y:7pt),[
      #section("book-contents","一、全书目录")
      #section("research-methods","二、研究目的、意义与方法")
      #section("body","三、成果内容、观点与建议")
      #section("innovation-impact","四、学术创新、价值与影响")
      #if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
        block(sticky:true,above:7pt,below:7pt,strong("五、主要参考文献"))
        render-bib(slots.bibliography)
      }
      #if has(english) {
        block(sticky:true,above:7pt,below:7pt,[#strong[六、英文版著作名称：] #english])
      }
    ])
    block(above:10.5pt,inset:(left:9.1pt),text(font:zh-sans,size:12pt)[此表可加附页。])
  } else {
    pos(72.25pt,block(width:100%,height:78.5pt,stroke:.5pt))
    pos(161.2pt,note(9.1pt,text(font:zh-sans,size:12pt,top-edge:12pt)[此表可加附页。]))
  }
}

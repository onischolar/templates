#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  let W=460.65pt
  let title=meta.at("title",default:"")
  let cat=meta.at("project_category",default:"")
  let has(x)=x not in (none,"",[],[ ])
  let get(k)=slots.at(k,default:[])
  let show-bib=(slots.at("bibliography", default: none) not in (none, [], [ ]))
  let content-keys=("topic-note","body","innovation","prior-results")
  let filled=content-keys.any(k=>has(get(k))) or show-bib
  let song=latin-serif.slice(0,2)+zh-serif
  let blackfont=latin-serif.slice(0,2)+zh-sans
  let kaifont=latin-serif.slice(0,2)+zh-kai
  set document(title:if has(title){title}else{"南充市哲学社会科学研究规划项目课题设计论证活页"},author:())
  set page(paper:"a4",margin:(top:104.9pt,bottom:99.2pt,left:74.05pt,right:60.58pt),header:none,footer-descent:32.05pt,
    footer:context {
      let n=counter(page).get().first()
      align(if calc.odd(n){right}else{left},text(font:song,size:12pt)[— #text(size:14pt,weight:"bold",str(n)) —])
    })
  set text(font:song,size:10.5pt,lang:"zh",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:9.5pt,spacing:9.5pt,justify:false)
  set table(align:left+top)
  show heading:set block(sticky:true,above:9.5pt,below:9.5pt)
  show heading:set text(font:blackfont,size:10.5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.caption.where(kind:table):it=>block(sticky:true,breakable:false,it)
  show figure.where(kind:image):it=>context{let gap=text.size+par.leading;if it.placement==none{block(above:gap,below:gap,it)}else{set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}}
  let cap(c)=text(weight:"bold",c)
  let reg-box=table(columns:(58.65pt,68.85pt),inset:(left:8.15pt,right:3pt,top:0pt,bottom:0pt),
    stroke:none,align:left+horizon,
    table.cell(stroke:(left:1.45pt,top:1.45pt,bottom:1.45pt),block(width:100%,height:48.55pt,align(horizon,cap([登记号])))),
    table.cell(stroke:(top:1.45pt,right:1.45pt,bottom:1.45pt,left:.72pt),[]))
  place(top+left,dx:111.1pt,dy:6.4pt,text(font:blackfont,size:15pt,weight:"bold",tracking:1.25pt,[课 题 设 计 论 证（活页）]))
  place(top+right,dy:7.02pt,reg-box)
  v(64.57pt)
  let choices=(("W",[W.重大委托项目]),("A",[A. 重点项目]),("B",[B. 一般项目]),("C",[C.青年项目]))
  let category-row=grid(columns:(1.20fr,1fr,1fr,1fr),align:center,
    ..choices.map(((k,t))=>if cat==k{underline(offset:2pt,stroke:.55pt,t)}else{t}))
  table(columns:(57.9pt,W - 57.9pt),inset:0pt,
    stroke:none,
    table.cell(stroke:(top:1.45pt,left:1.45pt,right:.48pt,bottom:.48pt),align:left+horizon,
      block(width:100%,height:30.92pt,pad(left:7.8pt,align(horizon,cap([课题名称]))))),
    table.cell(stroke:(top:1.45pt,right:1.45pt,bottom:.48pt),align:left+horizon,
      block(width:100%,inset:(x:7.5pt,y:5pt),if has(title){title})),
    table.cell(stroke:(left:1.45pt,right:.48pt,bottom:.48pt),align:left+horizon,
      block(width:100%,height:33.75pt,pad(left:7.8pt,align(horizon,cap([项目类别]))))),
    table.cell(stroke:(right:1.45pt,bottom:.48pt),align:center+horizon,
      block(width:100%,inset:(left:8pt,right:11pt),cap(category-row))))
  block(width:W,height:if filled {auto}else{364.38pt},breakable:filled,above:0pt,below:0pt,
    stroke:(left:1.45pt,right:1.45pt,bottom:1.45pt),
    inset:(left:5.4pt,right:5.4pt,top:5.73pt,bottom:8pt),{
      text(weight:"bold",tracking:-.17pt,[1．选题：本课题市内外研究现状述评，选题的意义。2．内容：本课题研究的基本思路（包括视角、#linebreak()方法、途径、目的），主要观点。3．价值：本课题创新之处，理论意义，应用价值。4．课题负责#linebreak()人近年来前期相关成果，主要参考文献（限填 10 项）。（请分 4 部分逐项填写，限 3000 字内）。])
      if filled {
        parbreak()
        for k in content-keys {
          if has(get(k)) {
            set par(first-line-indent:(amount:21pt,all:true))
            get(k);parbreak()
          }
        }
        if show-bib {
          heading(level:1,numbering:none,outlined:false,[参考文献])
          render-bib(get("bibliography"),size:10.5pt,leading:9.5pt)
        }
      }
    })
  v(2.5pt)
  block(width:W,breakable:false,above:0pt,below:0pt,inset:(left:5.27pt,right:5.35pt),{
    set text(font:kaifont,size:10.5pt,weight:"bold")
    set par(leading:5.5pt,spacing:5.5pt,first-line-indent:0pt)
    [注：1.活页文字表述中不得直接或间接透露个人信息或相关背景资料，否则取消参评资格。如前期相关研究成果只能填写成果名称、成果形式（如论文、专著、研究报告等）、成果数量，不得填写成果作者、单位、刊物或出版社名称、发表或出版时间等信息。]
    parbreak()
    for t in (
      [2.与本课题研究无关的成果以及主持或参加的各类项目等不能填写。],
      [3.课题负责人和参加者的成果要分开填写。],
      [4.课题负责人的前期研究成果不列入参考文献。],
      [5.必须填写项目名称和拟申报项目类别，登记号不填。],
    ) {h(21.12pt);t;parbreak()}
  })
}

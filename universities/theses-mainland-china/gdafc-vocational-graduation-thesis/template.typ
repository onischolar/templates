#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let m(k)={let v=meta.at(k,default:"");if v==none{""}else{v}}
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in ([],none)
  let blind=m("is_blind")==true
  let title=m("title")
  let design=m("degree_work")=="design"
  let kind=if design{"毕业设计"}else{"毕业论文"}
  let who=m("author")
  let ni=(amount:0pt,all:true)
  let plain(x)={set par(first-line-indent:ni,justify:false);x}
  let mid(x)=align(center,plain(x))
  let black(x,size:16pt)=text(font:zh-sans,size:size,weight:"bold",x)
  let gap=11.4pt
  let roman=<gdafc-front>
  let arabic=<gdafc-text>
  let kw-page=<gdafc-keywords>
  let foreword-page=<gdafc-foreword>
  let digits(n)=context{
    let r=query(roman)
    let a=query(arabic)
    if a.len()>0 and n>=a.first().location().page(){str(1+n - a.first().location().page())}
    else if r.len()>0 and n>=r.first().location().page(){numbering("I",1+calc.floor((n - r.first().location().page())/2))}
  }
  let odd()=pagebreak(to:"odd",weak:true)
  let br()=pagebreak(weak:true)
  set document(title:title,author:if blind or who==""{()}else{(who,)})
  set page(paper:"a4",margin:(left:32mm,right:25mm,top:30mm,bottom:25mm))
  set text(lang:"zh",size:12pt,font:zh-serif,top-edge:.9em,bottom-edge:-.1em)
  set par(first-line-indent:(amount:24pt,all:true),leading:gap,spacing:gap,justify:true)
  show raw.where(block:true):oni-raw-block
  let field(l,v,size:14pt)=grid(columns:(67pt,1fr),align:(left,center),column-gutter:3pt,
    text(size:size,weight:"bold",l),block(width:100%,stroke:(bottom:1.32pt),inset:(bottom:2pt),mid(text(size:size,weight:"bold",v))))
  if not blind{
    set par(first-line-indent:ni,leading:5pt,spacing:5pt,justify:false)
    v(33pt)
    mid(image("assets/crest.png",width:104.04pt))
    v(3.1pt)
    mid(image("assets/wordmark.png",width:333pt))
    v(4pt)
    mid(text(size:36pt,weight:"bold",kind))
    v(62pt)
    pad(left:42pt,right:75pt,[
      #field([题　目：],[#title])
      #if m("subtitle")!=""{v(4pt);field([], [——#m("subtitle")],size:12pt)}
      #v(44pt)
      #for (l,vv) in (([系　部：],m("department")),([专　业：],m("major")),([班　级：],m("cohort")),([学　号：],m("student_id")),([姓　名：],who),([指导教师：],m("supervisor"))){
        field(l,[#vv]);v(10.25pt)
      }
    ])
    v(16pt)
    mid(text(size:14pt,weight:"bold")[#if m("completion_date")==""{[　年　月]}else{[#m("completion_date")]}])
  }
  if not blind{
    odd()
    set par(first-line-indent:(amount:28pt,all:true),leading:17.2pt,spacing:17.2pt)
    let date(k)=if m(k)==""{[　　年　　月　　日]}else{[#m(k)]}
    let claim-title(x)=mid(text(font:zh-fangsong,size:22pt,x))
    place(top+left,dx:-42.5pt,dy:70.46pt,rect(width:510.3pt,height:579.2pt,stroke:.48pt))
    place(top+left,dx:-42.5pt,dy:455.06pt,line(length:510.3pt,stroke:.48pt))
    claim-title([广东茂名农林科技职业学院])
    v(-3pt)
    claim-title([毕业设计（论文）声明])
    v(12pt)
    pad(left:-13mm,right:-6mm,[
      #set text(size:14pt)
      #plain(black([一、作者原创性声明],size:14pt))
      #par[本人郑重声明：所呈交的毕业设计（论文）是本人在导师的指导下所取得的成果。除了文中特别加以标注引用的内容外，该毕业设计（论文）不存在下列情形：]
      #par[1.购买设计（论文）；]
      #par[2.由他人代写；]
      #par[3.剽窃他人作品和学术成果；]
      #par[4.伪造数据；]
      #par[5.有其他严重的毕业设计（论文）作假行为等情形。]
      #v(9pt)
      #par[如有不实之处，本人愿意承担相应的法律责任和一切后果。]
      #v(24pt)
      #plain([作者签名：])
      #align(right,plain(date("author_signature_date")))
      #v(12pt)
      #plain(black([二、指导老师意见：],size:14pt))
      #par[该毕业设计（论文）是由本人指导学生完成，本人已经审阅过论文的全部内容，并保证设计（论文）内容的真实可靠。]
      #v(12pt)
      #plain([指导老师签名：])
      #align(right,plain(date("supervisor_signature_date")))
    ])
  }
  if not blind and (has("assignment-scope") or has("assignment-plan") or has("assignment-resources")){
    odd()
    mid(black([广东茂名农林科技职业学院],size:22pt));v(12pt)
    mid(black([毕业设计（论文）任务书],size:22pt));v(15pt)
    mid([#m("department") 系　　#m("major") 专业]);v(55pt)
    plain([兹发给 #m("cohort") 班学生 #who 毕业设计（论文）任务书，内容如下：])
    v(10pt)
    plain([1.毕业设计（论文）题目：#title；]);v(10pt)
    plain([2.应完成的项目（包括课题简介、研究要达到的目标和任务等。如页面不够可另附纸张）：])
    let rules(n)={for _ in range(n){v(24.6pt);line(length:100%,stroke:.6pt)}}
    v(10pt);s("assignment-scope")
    rules(if has("assignment-scope"){9}else{12})
    br()
    plain([3.论文完成进度计划（如页面不够可另附纸张）：]);v(10pt);s("assignment-plan")
    rules(if has("assignment-plan"){5}else{6})
    plain([4.参考资料以及即将使用的工具等：]);v(10pt);s("assignment-resources")
    rules(if has("assignment-resources"){5}else{6})
    let pending(k)=if m(k)==""{[　　年　　月　　日]}else{[#m(k)]}
    plain([5.本毕业设计（论文）任务书于 #pending("assignment_start") 发出，应于 #pending("assignment_end") 完成，然后提交各系进行答辩。])
    v(24pt)
    for (lab,action) in (([指 导 教 师：],[审核]),([教研室主任：],[审核]),([系　主　任：],[批准])){
      mid([#lab#box(line(length:78pt,stroke:.5pt))#action　　年　　月　　日]);v(8pt)
    }
  }
  odd()
  let foot()=context{
    let n=here().page()
    let a=query(arabic)
    if calc.odd(n) or (a.len()>0 and n>=a.first().location().page()){
      place(bottom,dy:-34.5pt,block(width:100%,mid(text(size:9pt,font:latin-serif,digits(n)))))
    }
  }
  set page(footer:foot())
  [#metadata(none)#roman]
  let listing(l,p)=block(width:100%,plain([#link(l.location(),[#p#box(width:1fr,repeat([.],gap:.3pt))#digits(l.location().page())])]))
  let tocline(t,label)=context{
    let loc=query(label)
    if loc.len()>0{listing(loc.first(),t)}
  }
  mid(black([目录]));v(28pt)
  tocline([摘要],<gdafc-summary>)
  tocline([关键词],kw-page)
  tocline([前言],foreword-page)
  show outline.entry:e=>context{
    let elem=e.element
    let nums=if elem.numbering==none{[]}else{numbering(elem.numbering,..counter(heading).at(elem.location()))}
    listing(elem,[#nums#elem.body])
  }
  outline(title:none,depth:3)
  let heading0(label)={
    mid(black(label));v(15pt)
  }
  if has("abstract"){
    odd()
    [#metadata(none)<gdafc-summary>]
    heading0([摘要])
    s("abstract")
    if m("keywords")!=""{
      v(10pt)
      [#metadata(none)#kw-page]
      plain([#black([关键词：],size:12pt)#m("keywords").replace(regex("[;；，,] *"),"；")])
    }
  }
  if has("preface"){
    odd()
    [#metadata(none)#foreword-page]
    heading0([前言]);s("preface")
  }
  if has("body"){
    odd()
    [#metadata(none)#arabic]
    let nums(..ns)={
      let n=ns.pos()
      numbering(("一、","（一）","1.　","（1）","①").at(calc.min(n.len() - 1,4)),n.last())
    }
    set heading(numbering:nums)
    show heading:it=>{
      let lv=it.level
      let size=(16pt,15pt,14pt,12pt).at(calc.min(lv,4) - 1)
      block(above:gap,below:gap,width:100%,plain(black(it,size:size)))
    }
    set figure(gap:6pt)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.caption:set text(size:12pt,weight:"bold")
    show figure.caption:set par(first-line-indent:ni,justify:false,leading:3pt,spacing:3pt)
    show table.cell:set text(size:10.5pt)
    show table.cell:set par(first-line-indent:ni,leading:3pt,spacing:3pt,justify:false)
    show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
    show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
    let no-grid=(x,y)=>none
    set table(stroke:no-grid,align:center+horizon,inset:(x:6pt,y:4pt))
    let continue-grid=(x,y)=>none
    show table:t=>if t.stroke==continue-grid{t}else{context{
      let p=here().position()
      let h=t.children.find(x=>x.func()==table.header)
      if h==none{t}else{
        let lineup=context{
          if here().page()>p.page{
            let f=query(figure.where(kind:table)).filter(e=>{
              let q=e.location().position()
              q.page < p.page or (q.page==p.page and q.y <= p.y)
            }).at(-1,default:none)
            if f!=none and f.caption!=none{
              let n=counter(figure.where(kind:table)).at(f.location()).first()
              mid(text(size:12pt,weight:"bold")[表#(n)　#(f.caption.body)（续表）]);v(4pt)
            }
          }
        }
        let cols=t.columns.len()
        let head=table.header(table.cell(colspan:cols,inset:0pt,lineup),table.hline(stroke:1.2pt),..h.children,table.hline(stroke:.65pt),repeat:true)
        table(columns:t.columns,align:t.align,inset:t.inset,stroke:continue-grid,..t.children.map(x=>if x==h{head}else{x}),table.hline(stroke:1.2pt))
      }
    }}
    set math.equation(numbering:"(1)",number-align:right+horizon)
    s("body")
  }
  let tail(label,slot)={
    br()
    show heading.where(level:1):it=>{heading0(it.body)}
    heading(numbering:none,label)
    slot
  }
  if not blind and has("acknowledgements"){tail([致谢],s("acknowledgements"))}
  if has("appendix"){tail([附录],{show heading:set heading(outlined:false,numbering:none);s("appendix")})}
  if has("bibliography"){tail([参考文献],render-bib(s("bibliography"),size:12pt,leading:gap,entry-spacing:gap))}
}

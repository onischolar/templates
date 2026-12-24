#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let sg=latin-serif+zh-serif
  let he=zh-strong
  let s(k)=slots.at(k,default:none)
  let v0(k)=meta.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let p(k)=if v0(k)==none {""}else {v0(k)}
  let br()=pagebreak(weak:true)
  let blind=meta.is_blind
  let authors=if blind {()}else {meta.authors.map(a=>a.name)}
  let z=s("abstract")
  let en=s("abstract-en")
  let full=has(z) or has(en)
  let lab=<tgj-main>
  let rlab=<tgj-refs>
  let alab=<tgj-app>
  let alast=<tgj-thanks>
  let sz=(left:24mm,right:20mm,top:25.4mm,bottom:25.4mm)
  let tx(a,x,font:sg,bold:false)=text(font:font,size:a,top-edge:a,bottom-edge:0pt,weight:if bold {"bold"}else {"regular"},x)
  let ct(a,x,font:he,bold:false)=align(center,tx(a,x,font:font,bold:bold))
  let vg(h)=block(height:h,above:0pt,below:0pt)
  set document(title:meta.title,author:authors)
  set page(paper:"a4",margin:sz,header:none,footer:none)
  set text(font:sg,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"zh")
  set par(leading:7.5pt,spacing:7.5pt,first-line-indent:(amount:24pt,all:true),justify:true)
  let name=authors.join("、")
  let und(x)=block(width:100%,below:0pt,stroke:(bottom:.45pt),breakable:false,inset:(bottom:3pt),if has(x) {x}else {[ ]})
  if not blind {
    set par(first-line-indent:0pt,justify:false)
    v(105pt)
    ct(26pt,[天津工业大学],font:he,bold:true)
    v(56pt)
    ct(26pt,[继续教育毕业论文],font:he,bold:true)
    context {
      let title=ct(16pt,meta.title,font:sg,bold:true)
      let ext=calc.max(0pt,measure(block(width:166mm,title)).height - 16pt)
      v(calc.max(23pt,57pt - .6*ext));title
    }
    v(72pt)
    let cells=(([姓　　名],name),([学　　院],p("academy")),([专　　业],p("major")),([指导教师],p("supervisor")),([职　　称],p("rank")))
    align(center,grid(columns:(87pt,214pt),row-gutter:13pt,column-gutter:8pt,align:left+top,
      ..cells.map(x=>(tx(14pt,x.first(),font:he),und(tx(14pt,x.last())))).flatten()))
    if has(p("cover_month")) {v(25pt);ct(14pt,p("cover_month"),font:sg)}
    br()
    if full and v0("forms")!=false {
      let f(x)=tx(12pt,x,font:sg)
      let cel(x,w:1,h:0pt,a:center)=table.cell(colspan:w,align:a+horizon,
        block(width:100%,above:0pt,below:0pt,if h>0pt {block(height:h,above:0pt,below:0pt,if has(x) {f(x)})}else {f(x)}))
      let bodycell(k,h)=table.cell(colspan:5,align:left+top,if has(s(k)) {s(k)}else {vg(h)})
      let form(h,html)={
        v(18pt);ct(14pt,h,font:sg,bold:true);v(12pt)
        set table(stroke:.55pt,inset:(x:6pt,y:5pt),align:center+horizon)
        html
        br()
      }
      form([天津工业大学毕业论文任务书],table(columns:(.9fr,.6fr,.8fr,1fr,.82fr,.85fr),
        cel([题目]),cel(meta.title,w:5),
        cel([学生姓名]),cel(name),cel([学院名称]),cel(p("academy")),cel([专业班级]),cel(p("student_class")),
        cel([课题类型]),cel(p("project_type"),w:5),
        cel([课题意义]),bodycell("assignment-purpose",73pt),cel([任务与进度要求]),bodycell("assignment-schedule",96pt),
        cel([主要参考文献]),bodycell("assignment-references",90pt),
        cel([起止日期]),cel(p("schedule_span"),w:5),cel([备注]),bodycell("assignment-note",25pt),
        cel([院长　　　　　　 系主任　　　　　　 指导教师],w:6,h:32pt)))
      form([毕业论文开题报告表],[
        #align(center,p("proposal_date"))
        #v(6pt)
        #table(columns:(.65fr,1fr,.6fr,1fr,.6fr,1fr,.6fr,1fr),
          cel([姓名]),cel(name),cel([学院]),cel(p("academy")),cel([专业]),cel(p("major")),cel([班级]),cel(p("student_class")),
          cel([题目]),cel(meta.title,w:4),cel([指导教师]),cel(p("supervisor"),w:2),
          table.cell(colspan:8,align:left+top,[
            一、与本课题有关的国内外研究情况、课题研究的主要内容、目的和意义：
            #for (k,t) in (("proposal-context",[与本课题有关的国内外研究情况：]),("proposal-content",[课题研究的主要内容：]),("proposal-goal",[目的和意义：])) {
              par(t);if has(s(k)) {s(k)}else {vg(24pt)}
            }
          ]),
          table.cell(colspan:8,align:left,[二、进度及预期结果]),
          cel([起止日期],w:2),cel([主要内容],w:3),cel([预期结果],w:3),
          table.cell(colspan:8,align:left+top,if has(s("proposal-plan")) {s("proposal-plan")}else {vg(42pt)}),
          cel([完成课题的现有条件],w:2),table.cell(colspan:6,align:left+top,if has(s("proposal-conditions")) {s("proposal-conditions")}else {vg(35pt)}),
          cel([审查意见],w:2),cel([指导教师：　　　　年　月　日],w:6,h:33pt,a:right),
          cel([学院意见],w:2),cel([主管领导：　　　　年　月　日],w:6,h:33pt,a:right))
      ])
      let criteria=(
        ([选题],[能体现本专业培养目标，使学生得到较全面训练。题目大小、难度适中，学生工作量饱满，经努力能完成。],10),
        ([],[题目与生产、科研等实际问题结合紧密。],10),
        ([课题调研、文献检索],[能独立查阅文献以及从事其他形式的调研，能较好地理解课题任务并提出实施方案；有分析整理各类信息，从中获取新知识的能力。],15),
        ([论文撰写],[结构严谨，理论、观点、概念表达准确、清晰。],10),
        ([],[文字通顺，用语正确，基本无错别字和病句，图表清楚，书写格式符合规范。],10),
        ([外文应用],[能正确引用外文文献，翻译准确，文字流畅。],5),
        ([论文水平],[论文论点正确，论点与论据协调一致，论据充分支持论点，论证过程有说服力。],15),
        ([],[有必要的数据、资料支持，数据、资料翔实可靠，得出的结论有可验性。],15),
        ([],[论文有独到见解或有一定实用价值。],10),
      )
      form([天津工业大学本科毕业论文评阅表],table(columns:(1fr,3fr,.55fr,.7fr),
        cel([题目]),cel(meta.title,w:3),cel([学生姓名]),cel(name),cel([学生班级]),cel(p("student_class")),
        cel([指导教师姓名]),cel(p("supervisor"),w:3),
        cel([评审项目]),cel([指标]),cel([满分]),cel([评分]),
        ..criteria.map(x=>(cel(x.at(0)),cel(x.at(1),a:left),cel(str(x.at(2))),cel([]))).flatten(),
        cel([合计],w:2),cel([100]),cel([]),
        table.cell(colspan:4,align:left,[意见及建议：#vg(60pt)#align(right,[评阅人签名：　　　年　月　日])])))
      form([天津工业大学毕业论文成绩考核表],table(columns:(1fr,)*12,
        cel([学生姓名],w:2),cel(name,w:2),cel([学院名称],w:2),cel(p("academy"),w:2),cel([专业班级],w:2),cel(p("student_class"),w:2),
        cel([题目],w:2),cel(meta.title,w:10),
        table.cell(colspan:12,align:left,[1．毕业设计（论文）指导教师评语及成绩：#vg(100pt)成绩：#align(right,[指导教师签字：　　　年　月　日])]),
        table.cell(colspan:12,align:left,[2．毕业设计（论文）答辩委员会评语及成绩：#vg(100pt)成绩：#align(right,[答辩主席（或组长）签字：　　　年　月　日])]),
        table.cell(colspan:12,align:left,[3．毕业设计（论文）总成绩：]),
        cel([a.指导教师给定成绩],w:3),cel([b.评阅教师给定成绩],w:3),cel([c.毕业答辩成绩],w:3),cel([总成绩\ (a×0.3+b×0.2+c×0.5)],w:3),
        cel([],h:27pt,w:3),cel([],h:27pt,w:3),cel([],h:27pt,w:3),cel([],h:27pt,w:3)))
    }
  }
  let abs(x,k,t,key,english:false)=if has(x) {
    v(28pt);ct(15pt,t,font:if english {latin-serif}else {he},bold:english);v(19.5pt)
    {
      set text(font:latin-serif,lang:"en") if english
      x
      let kw=v0(k)
      if has(kw) {
        v(19.5pt)
        set par(first-line-indent:0pt)
        par(tx(12pt,key,font:if english {latin-serif}else {he},bold:true)+kw.replace(regex("[,;，；] *"),if english {";"}else {"；"}))
      }
    }
    br()
  }
  abs(z,"keywords",[摘　　要],[关键词：])
  abs(en,"keywords_en",[ABSTRACT],[Key words: ],english:true)
  let chap-num(n)=numbering("一",n)
  let circle(n)=numbering("①",n)
  let no(..x)={
    let a=x.pos();let d=a.len();let n=a.last()
    if d==1 {[第#chap-num(n)章]}
    else if d==2 or (d==3 and p("heading_style")!="three") {a.map(str).join(".")}
    else if d==3 or (d==4 and p("heading_style")!="three") {[（#n）]}
    else if d==(if p("heading_style")=="three" {4}else {5}) {circle(n)}
    else {a.map(str).join(".")}
  }
  let bodypage(at)=context {
    let r=query(lab).at(0,default:none)
    if r!=none {str(at.page() - r.location().page())}
  }
  set heading(numbering:no)
  let inline-depth=if p("heading_style")=="three" {3}else {4}
  show heading:it=>{
    let d=it.depth
    let a=if d==1 {15pt}else if d < 4 {14pt}else {12pt}
    let printed()=context {
      let pr=if it.numbering==none {[]}else {[#numbering(it.numbering,..counter(heading).get())#h(if d==1 {1em}else {.4em})]}
      tx(a,pr+it.body,font:if d < inline-depth {he}else {sg})
    }
    if d>=inline-depth {printed()}else {
      block(width:100%,above:8pt,below:if d==1 {12pt}else {0pt},sticky:true,{
        set par(first-line-indent:0pt,justify:false)
        if d==1 {align(center,printed())}else {printed()}
      })
    }
  }
  let bib=s("bib_entries")
  let ap=s("appendix")
  let ak=s("acknowledgements")
  let hasbib=slots.at("bibliography",default:none) not in (none,[],[ ])
  let hasak=not blind and has(ak)
  if full {
    v(27pt);ct(15pt,[目　　录]);v(19.5pt)
    let row(nn,at,d)=block(width:100%,above:0pt,below:8pt,{
      set par(first-line-indent:0pt,justify:false)
      link(at,[#h((d - 1)*14pt)#tx(if d==1 {14pt}else {12pt},nn)#box(width:1fr,repeat([.],gap:.5pt))#tx(12pt,bodypage(at))])
    })
    context {
      show outline.entry:o=>context {
        let a=o.element;let p=a.location()
        row((if a.numbering==none {[]}else {[#numbering(a.numbering,..counter(heading).at(p))#h(.6em)]})+a.body,p,a.depth)
      }
      outline(title:none,depth:2)
      let stages=((hasbib,rlab,[参考文献]),(has(ap),alab,[附　　录]),(hasak,alast,[谢　　辞]))
      for (ok,tag,content) in stages {if ok and query(tag).len()>0 {row(content,query(tag).first().location(),1)}}
    }
    br()
  }
  let head=context {
    let r=query(lab).at(0,default:none)
    let a=query(rlab).at(0,default:none)
    let app=query(alab).at(0,default:none)
    let thanks=query(alast).at(0,default:none)
    let pg=here().page()
    let ordinary=r!=none and pg>r.location().page() and not ((a!=none and pg>=a.location().page()) or (app!=none and pg>=app.location().page()) or (thanks!=none and pg>=thanks.location().page()))
    if ordinary {
      let year=if blind {""}else {p("cohort")}
      if year!="" {ct(9pt,[天津工业大学继续教育#year 届本科生毕业论文],font:sg)}
      else {ct(9pt,[天津工业大学继续教育本科生毕业论文],font:sg)}
    }else {v(9pt)}
    if (app==none or pg < app.location().page()) and (thanks==none or pg < thanks.location().page()) {v(1pt);line(length:100%,stroke:.75pt)}
  }
  set page(header:head,header-ascent:32%,footer:context align(center,tx(9pt,bodypage(here()))),footer-descent:38%)
  [#metadata(none)#lab]
  set super(size:9pt)
  set figure(gap:6pt)
  set figure.caption(separator:h(.6em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:sg,size:10.5pt,top-edge:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption.where(position:top):set block(sticky:true)
  show table.cell:set text(font:sg,size:10.5pt,top-edge:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt)
  set table(stroke:.45pt,inset:(x:5pt,y:5pt),align:center+horizon)
  set math.equation(number-align:right+horizon)
  let flow(xs,chap)=if xs.len()>0 {
    let cap(n)=numbering("1-1",chap,n)
    show figure.where(kind:image):set figure(numbering:cap,supplement:[图])
    show figure.where(kind:table):set figure(numbering:cap,supplement:[表])
    let unchanged=(x,y)=>.45pt
    show table:t=>if t.stroke==unchanged {t}else {context {
      let start=here().position()
      let old=t.children.find(x=>x.func()==table.header)
      if old==none {t}else {
        let lab=context {
          if here().page()>start.page {
            let fs=query(figure.where(kind:table)).filter(f=>f.location().page()<=start.page)
            if fs.len()>0 {
              let f=fs.last();let loc=f.location()
              let n=numbering(f.numbering,..counter(figure.where(kind:table)).at(loc))
              block(inset:(bottom:5pt),align(right,tx(10.5pt,[续表 #n])))
            }
          }
        }
        let top=table.header(table.cell(colspan:t.columns.len(),stroke:none,inset:0pt,lab),..old.children,repeat:true)
        table(columns:t.columns,rows:t.rows,align:t.align,inset:t.inset,stroke:unchanged,..t.children.map(x=>if x==old {top}else {x}))
      }
    }}
    set math.equation(numbering:n=>[（#cap(n)）],supplement:[式])
    let out=()
    let following=false
    for x in xs {
      if x.func()==heading and x.depth>=inline-depth {
        out.push(x);following=true
      }else if x.func()==parbreak and following {
      }else {
        if following {out.push(h(.35em))}
        out.push(x);following=false
      }
    }
    out.join()
  }
  let b=s("body")
  if has(b) {
    let run=();let ch=0
    let seq=if b.func()==[].func() {b.children}else {(b,)}
    for it in seq {
      if it.func()==heading and it.depth==1 and it.at("outlined",default:true) {
        flow(run,calc.max(1,ch));run=()
        if ch>0 {br()}
        ch+=1
        v(15pt)
        if it.body==[结论] or it.body==[结　论] {heading(numbering:none,it.body)}else {it}
        counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
      }else {run.push(it)}
    }
    flow(run,calc.max(1,ch))
  }
  if hasbib {
    br();[#metadata(none)#rlab];v(11pt);block(above:0pt,below:0pt,tx(14pt,[参考文献],font:he));v(8pt)
    {
      set text(font:sg,size:10.5pt,top-edge:10.5pt)
      set par(first-line-indent:0pt,justify:false,leading:7pt,spacing:7pt)
      {render-bib(slots.at("bib_manual", default: none),leading:7pt,entry-spacing:7pt);if bib!=none and bib.len()>0{oni-bib-default(entries:bib,leading:7pt,entry-spacing:7pt)}}
    }
  }
  if has(ap) {
    br();[#metadata(none)#alab];v(11pt);block(above:0pt,below:0pt,tx(16pt,[附　录],font:he));v(19.5pt)
    show heading:set heading(numbering:none,outlined:false)
    ap
  }
  if hasak {br();[#metadata(none)#alast];v(11pt);ct(16pt,[谢　　辞]);v(19.5pt);ak}
}

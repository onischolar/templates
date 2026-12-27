#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  show std.heading: set text(size:12pt)
  let blind=meta.is_blind
  let g(k)={let v=meta.at(k,default:"");if v==none {""} else {v}}
  let p(k)=if blind {""} else {g(k)}
  let cols(s)=s.replace("｜","|").split("|")
  let at(r,i)=r.at(i,default:"")
  let aa=if blind {()} else {meta.authors}
  let boss=aa.at(0,default:(:))
  let team=aa.slice(calc.min(1,aa.len()))
  let who(x)=x.at("name",default:"")
  let aff(x)=x.at("affiliation_list",default:()).map(o=>o.name).join("；")
  let unit=if p("unit")=="" {aff(boss)} else {p("unit")}
  let br()=pagebreak(weak:true)
  let td(n,c)=table.cell(colspan:n,c)
  let hc(h,c)=grid(columns:(0pt,1fr),align:horizon,box(height:h),c)
  let vc(s,gap:2pt)={set par(leading:gap,spacing:gap);for (i,c) in s.clusters().enumerate(){if i>0 {linebreak()};text(c)}}
  let w(s,width)=context {
    for m in (if s==none {""} else {str(s)}).matches(regex("[!-~]+|[^!-~]+")) {
      let t=m.text
      if t.match(regex("^[!-~]+$"))==none or measure(text(t)).width <= width {text(t)} else {
        let o="";for c in t.clusters() {if o!="" and measure(text(o+c)).width>width {text(o);linebreak();o=c}else{o+=c}};text(o)
      }
    }
  }
  let hd(t)=block(sticky:true,above:0pt,below:10pt,pad(left:21pt,text(font:zh-sans,size:14pt,t)))
  let footer= context {
    let n=counter(page).get().first()
    pad(right:108pt,align(if calc.rem(n,2)==0 {left} else {right},text(font:latin-serif,size:14pt)[— #n —]))
  }
  set document(title:meta.title,author:aa.map(who))
  set page(paper:"a4",margin:(left:79pt,right:78pt,top:106pt,bottom:76pt),footer:footer)
  set text(font:zh-fangsong,size:12pt,lang:"zh",overhang:false,top-edge:1em,bottom-edge:0pt)
  set par(leading:11pt,spacing:11pt)
  let cv(f)={
    text(font:zh-sans,size:16pt)[附件 2];v(34pt*f)
    align(center,{
      text(font:zh-sans,size:24pt)[2026 年度南通市社科研究课题];v(6pt*f)
      text(font:zh-sans,size:24pt)[（艺术学专项）];v(24pt*f)
      text(font:zh-sans,size:36pt,tracking:4pt)[申报书]
    })
    v(59pt*f)
    pad(left:21pt,right:53pt,{
      set text(font:zh-sans,size:15pt)
      for (k,x) in (([课题名称],meta.title),([选题序号],g("topic_no")),([课题负责人],who(boss)),([所在单位],unit),([申报日期],p("date"))){
        grid(columns:(123pt,1fr),align:left+bottom,text(tracking:3pt,k),block(width:100%,above:0pt,below:0pt,if x=="" {box(height:15pt)}else{w(x,233pt)}))
        v(15pt*f)
      }
    })
    v(118pt*f);align(center,text(font:zh-kai,size:15pt)[南通市哲学社会科学界联合会印制])
  }
  context {
    let fit(l:0.0,h:1.0,n:10)={let f=(l+h)/2;if n==0 {l}else if measure(block(width:438pt,cv(f))).height < 652pt {fit(l:f,h:h,n:n - 1)}else{fit(l:l,h:f,n:n - 1)}}
    cv(fit())
  }
  if not blind {
    br();v(29pt);align(center,text(font:zh-serif,weight:"bold",size:22pt)[申报者的承诺]);v(38pt)
    {
      set text(size:16pt);set par(leading:13pt,spacing:13pt,first-line-indent:2em)
      [本人将严格遵守学术和科研诚信原则，对填写的本表各项内容的真实性负责，保证没有知识产权的争议。如获立项，我承诺以本表为有约束力的协议，遵守南通市哲学社会科学界联合会的有关规定，按计划认真开展研究工作，取得预期研究成果。南通市哲学社会科学界联合会有权使用本表所有数据和资料。]
      v(53pt);pad(left:212pt,[申报者（签章）：]);v(28pt);pad(left:316pt,[年　月　日])
    }
  }
  br();hd([一、课题数据])
  let f=cols(p("profile"));let c=cols(p("contact"));let a=cols(p("bank"))
  let cc=(100pt,154pt,71pt,31pt,59pt,52pt)
  pad(left:-12pt,right:-17pt,table(columns:cc,stroke:.65pt,align:center+horizon,inset:5pt,
    hc(23pt,[课题负责人]),w(who(boss),144pt),[性 别],w(at(f,0),21pt),[出生年月],w(at(f,1),42pt),
    hc(24pt,[学历/学位]),w(at(f,2),143pt),td(2,[职务/职称]),td(2,w(at(f,3),85pt)),
    hc(208pt,[以往承担课题#linebreak()和学术研究#linebreak()主要情况]),td(5,align(left,if blind {[]}else{slots.at("experience",default:[])})),
    hc(44pt,[联 系 人]),w(at(c,0),143pt),td(2,[联 系 人手 机 号]),td(2,w(at(c,1),85pt)),
    hc(59pt,[资 助 经#linebreak()费#linebreak()汇 款 账#linebreak()户]),w(at(a,0),143pt),td(2,[开 户 行 及#linebreak()开户人姓名]),td(2,{w(at(a,1),85pt);if at(a,1)!="" and at(a,2)!=""{linebreak()};w(at(a,2),101pt)})))
  let r=p("team").split("\n").filter(s=>s!="").map(cols)
  let count=if team.len()==0 {4} else {team.len()}
  let ds=(33pt,67pt,31pt,27pt,96pt,71pt,66pt,76pt)
  pad(left:-12pt,right:-17pt,table(columns:ds,stroke:.65pt,align:center+horizon,inset:4pt,
    table.header(repeat:true,table.cell(inset:(x:0pt,y:3pt),text(size:10pt)[课题组#linebreak()成员]),hc(24pt,[姓 名]),[性别],[年龄],[研究领域],[学历/学位],[职务/职称],[所在部门]),
    ..range(count).map(i=>{
      let a=team.at(i,default:(:));let b=r.at(i,default:())
      ([],hc(21pt,w(who(a),58pt)),table.cell(breakable:false,w(at(b,0),23pt)),table.cell(breakable:false,w(at(b,1),19pt)),w(at(b,2),88pt),w(at(b,3),63pt),w(at(b,4),58pt),w(aff(a),68pt))
    }).flatten()))
  if not blind {v(9pt);text(font:zh-kai,size:12pt)[注：除高校、党校外，资助经费汇款账户一般为课题组成员个人账户。]}
  br();hd([二、课题设计论证（请按要求填写，可以附页，2000 字以内）])
  block(width:100%,stroke:.65pt,breakable:true,inset:7pt,above:0pt,below:0pt,context {
    set par(leading:12pt,spacing:12pt,first-line-indent:2em)
    [1.课题研究的背景意义；];parbreak()
    [2.课题研究的主要内容、基本思路方法及主要观点；];parbreak()
    [3.调研计划及实施方案（要点）。];parbreak()
    let contents={slots.at("body",default:[]);if slots.bibliography not in (none,[],[ ]) {render-bib(slots.bibliography)}}
    let h=measure(block(width:424pt,contents)).height;contents
    if h < 504pt {v(504pt - h)}
  });v(9pt)
  text(font:zh-kai)[注：课题研究的主要内容为填报重点，须详细填写。]
  if not blind {
    br();hd([三、课题负责人单位意见])
    block(width:100%,stroke:.65pt,inset:7pt,above:0pt,below:0pt,breakable:false,{
      set par(leading:3pt,spacing:3pt,first-line-indent:2em)
      [申报书所填写的内容是否属实；本课题负责人或参加者的政治业务素质是否适合承担课题的研究工作；本单位能否提供完成本课题所需的时间和条件；能否给予相应的配套经费；是否同意承担本课题的管理任务和信誉保证。]
      v(10pt);pad(left:193pt,[单　位　公　章]);v(6pt);pad(left:193pt,[单位负责人签名：]);v(10pt);align(right,[年　　 月　　 日]);v(6pt)
    })
    v(10pt);hd([四、专家组评审意见])
    let t1=(52pt,45pt,84pt,54pt,96pt,63pt,44pt)
    table(columns:t1,stroke:.65pt,inset:4pt,align:center+horizon,
      td(2,hc(20pt,[专家人数])),td(3,[]),[表决结果],[],
      td(2,hc(20pt,[赞成票])),[],[反对票],[],[弃权票],[],
      hc(68pt,vc("建议立项意见")),td(6,align(bottom+left,[专家组负责人签字：　　　　 年　 月　 日])),
      vc("评审未通过原因"),td(6,align(left,{
        set par(leading:3pt,spacing:3pt)
        for x in (
          [1.申报题目不够重要；],[2.课题设计目标不够明确；],[3.课题创新性不够；],[4.课题论证不充分；],
          [5.课题研究的基本思路或方法欠妥；],[6.负责人或课题组的研究力量不宜承担此课题；],
          [7.不具备完成本课题所需的其他条件；],[8.经过比较，本课题有更合适的承担者；],[9.其他原因（加以说明）：],
        ){x;parbreak()}
        v(6pt);[专家组负责人签字：　　　　 年　 月　 日]
      })))
    v(10pt);hd([五、南通市哲学社会科学界联合会审批意见])
    block(width:100%,stroke:.65pt,inset:7pt,above:0pt,below:0pt,breakable:false,{v(94pt);[负责人签章：　　　　　　　　 年　　 月　　 日]})
  }
}

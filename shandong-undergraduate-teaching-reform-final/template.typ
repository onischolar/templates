#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let blind=meta.is_blind
  let get(k)={let x=meta.at(k,default:"");if x==none {""} else {x}}
  let pv(k)=if blind {""} else {get(k)}
  let body(k)=slots.at(k,default:[])
  let split(s)=s.replace("｜","|").split("|")
  let a(r,i)=r.at(i,default:"")
  let value(k,i)=a(split(pv(k)),i)
  let rr(k)=get(k).split("\n").filter(x=>x!="").map(split)
  let people=if blind {()} else {meta.authors}
  let owner=people.at(0,default:(:))
  let leader=owner.at("name",default:"")
  let others=if people.len()>1 {people.slice(1)} else {()}
  let institution(per)=per.at("affiliation_list",default:()).map(x=>x.name).join("；")
  let category=get("kind")
  let kind=(regular:"面上项目",key:"重点项目",major:"重大项目").at(category,default:"")
  let title=meta.title
  let edge=.65pt
  let br()=pagebreak(weak:true)
  set document(title:title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(left:82.2pt,right:65pt,top:72.5pt,bottom:69pt),header:none,footer:none)
  set text(font:zh-fangsong,size:14pt,top-edge:1em,bottom-edge:0pt,overhang:false,lang:"zh")
  set par(leading:11.75pt,spacing:11.75pt,justify:false)
  let w(s,x)=context {
    for m in (if s==none {""} else {s}).matches(regex("[!-~]+|[^!-~]+")) {
      let k=m.text
      if k.match(regex("^[!-~]+$"))==none or measure(text(k)).width <= x {text(k)} else {
        let t=""
        for c in k.clusters() {if t!="" and measure(text(t+c)).width > x {text(t);linebreak();t=c} else {t+=c}}
        text(t)
      }
    }
  }
  let cent(t,s)=block(width:100%,above:0pt,below:0pt,align(center,text(size:s,t)))
  let hd(t)=block(width:100%,above:0pt,below:9pt,sticky:true,t)
  let outer(t)=pad(left:-20.2pt,block(width:480.7pt,above:0pt,below:0pt,t))
  let cell(t,h,al:center)=grid(columns:(0pt,1fr),align:al+horizon,box(height:calc.max(0pt,h)),t)
  let row(t,h,hold:false)=context {
    let q=measure(block(width:466.7pt,t)).height
    outer(block(width:480.7pt,above:0pt,below:0pt,inset:7pt,stroke:edge,breakable:not hold,{t;if q < h - 14pt {v(h - 14pt - q)}}))
  }
  let dd=[年　　月　　日]
  let line-sign(x)=block(width:100%,above:0pt,below:0pt,align(right,x))
  let cover(f)={
    v(31pt*f);cent(text(font:zh-serif,weight:"bold",tracking:5pt)[山东省高等学校],22pt);v(8pt*f);cent(text(font:zh-serif,weight:"bold",tracking:4pt)[本科教学改革研究项目结题验收报告],22pt)
    v(77pt*f)
    pad(left:53.5pt,{
      set text(font:zh-sans,size:15pt)
      for (k,t) in (([项 目 名 称：],title),([项 目 类 别：],kind),([项 目 编 号：],pv("code")),
        ([项目主持人：],leader),([学 校 名 称：],pv("school")),([结题验收日期：],pv("accept_date"))) {
        grid(columns:(109pt,260pt),align:left+bottom,k,block(width:100%,above:0pt,below:0pt,{if t=="" {box(height:15pt)} else {w(t,254pt)}}))
        v(8pt*f)
      }
    })
    v(88pt*f);cent(text(font:zh-sans)[山东省教育厅制],15pt)
  }
  context {
    let f(l:0.0,h:1.0,n:9)={
      let m=(l+h)/2
      if n==0 {l} else if measure(block(width:448pt,cover(m))).height < 690pt {f(l:m,h:h,n:n - 1)} else {f(l:l,h:m,n:n - 1)}
    }
    cover(f())
  }
  br();v(32pt);cent(text(font:zh-sans,tracking:9pt)[填表说明],18pt);v(43pt)
  {
    set par(leading:16pt,spacing:16pt,first-line-indent:28pt)
    [1.结题验收报告统一用 A4 纸双面打印，正文字号不小于 4 号字。结题验收报告与附件合装成册。]
    parbreak()
    [2.结题验收报告须填写专家评价意见、项目验收组织单位意见，并加盖单位公章。重大项目的结题验收报告省教育厅、学校、项目团队各留一份，重点和面上项目的结题验收报告，学校、项目团队各留一份。]
  }
  br()
  outer(table(columns:(87.8pt,110.1pt,112.6pt,170.2pt),stroke:edge,inset:4pt,align:center+horizon,
    cell([项目名称],21.2pt),table.cell(colspan:3,w(title,379pt)),
    cell([项目编号],20.1pt),w(pv("code"),100pt),[项目类别],w(kind,160pt),
    cell([起始日期],19.8pt),w(value("dates",0),100pt),[结项日期],w(value("dates",1),160pt),
    cell([主 持 人],20.8pt),w(leader,100pt),[出生年月],if value("lead",0)=="" {[年　月]} else {w(value("lead",0),160pt)},
    cell([最后学历],21.1pt),w(value("lead",1),100pt),[学科领域],w(value("lead",2),160pt),
    cell([专业技术#linebreak()职　称],44.5pt),w(value("lead",3),100pt),[现任党政职务],w(value("lead",4),160pt),
    cell([现从事工#linebreak()作及专长],44.5pt),table.cell(colspan:3,w(value("lead",5),379pt)),
    cell([工作单位],21pt),table.cell(colspan:3,w(if pv("school")=="" {institution(owner)} else {pv("school")},379pt)),
    cell([办公电话],21.1pt),w(value("lead",6),100pt),[手机号码],w(value("lead",7),160pt),
    cell([电子信箱],21pt),table.cell(colspan:3,w(value("lead",8),379pt))))
  let team=rr("members")
  let filled=calc.max(others.len(),team.len())
  let ns=if blind or filled==0 {6} else {filled}
  let widths=(87.8pt,66.6pt,42.3pt,43.3pt,70.7pt,170pt)
  let labels=([姓 名],[职 称],[职 务],[学科领域],[工作单位])
  let member-cell(i)={
    let per=others.at(i,default:(:));let ro=team.at(i,default:())
    (cell(w(per.at("name",default:""),57pt),30pt),w(if blind {""} else {a(ro,0)},34pt),
      w(if blind {""} else {a(ro,1)},35pt),w(if blind {""} else {a(ro,2)},62pt),
      w(if blind {""} else if a(ro,3)=="" {institution(per)} else {a(ro,3)},160pt))
  }
  outer(table(columns:widths,stroke:edge,inset:4pt,align:center+horizon,
    ..(if ns <= 6 {(table.cell(rowspan:ns+1,[项#linebreak()目#linebreak()组#linebreak()成#linebreak()员]),..labels)}
      else {(table.header(repeat:true,[项目组成员],..labels),)}),
    ..range(ns).map(i=>(..(if ns <= 6 {()} else {([],)}),..member-cell(i))).flatten()))
  br()
  outer(table(columns:(87.8pt,392.9pt),stroke:edge,inset:5pt,align:left+horizon,
    cell(align(center)[项目信息及#linebreak()项目组成员#linebreak()变动情况],75.1pt),w(pv("member_changes"),380pt)))
  row({hd([1.项目研究的重点和难点（不超过 800 字）]);body("body")},134.7pt)
  row({hd([2.项目主要改革成果和实践效果（不超过 1000 字）]);body("results")},106.1pt)
  row({hd([3.项目成果创新点及特色（不超过 800 字）]);body("innovation")},113.9pt)
  row({hd([4.项目成果水平和实际推广应用价值（不超过 800 字）]);body("application")},104.8pt)
  row({
    hd([5.项目研究经费收支情况（总经费及每项经费来源，每项经费支出及用途）])
    [(1)项目研究经费：#w(value("funds",0),62pt)（万元），其中省教育厅划拨经费：#w(value("funds",1),75pt)]
    parbreak();pad(left:113pt)[学校配套经费：#w(value("funds",2),250pt)]
    parbreak();pad(left:113pt)[自筹经费：#w(value("funds",3),250pt)]
    v(7pt);[(2)项目经费支出：#w(value("funds",4),63pt)（万元），其中（支出用途明细）：]
    if not blind {for x in rr("expense") {parbreak();w(a(x,0),260pt);h(12pt);w(a(x,1),145pt)}}
    if not blind {v(27pt);line-sign([学校财务部门（章）#linebreak()#dd])}
  },255pt)
  row({hd([6.项目成果材料目录（不超过 800 字）]);body("material-index")},71pt)
  if not blind {
    row({
      hd([7.验收专家组评价意见（专家组填写，根据项目的研究水平、创新价值、实际进展、目标达成度和应用推广情况等，写明结论性意见。）])
      v(28pt);line-sign([专家组组长签字：　　　　　#linebreak()#dd])
    },161pt,hold:true)
    let h=([姓 名],[工作单位],[学科#linebreak()领域],[职 称],[备 注],[签 字])
    outer(table(columns:(45pt,52.9pt,141.7pt,47.3pt,47.2pt,47.3pt,99.3pt),stroke:edge,inset:3pt,align:center+horizon,
      table.cell(rowspan:6,[验#linebreak()收#linebreak()专#linebreak()家#linebreak()名#linebreak()单]),..h,
      ..range(5).map(i=>(cell([],14pt),[],[],[],[],[])).flatten()))
    row([备注栏：专家身份如果是本科教学工作审核评估专家或省级及以上教学指导委员会委员或省级及以上教学成果奖（一等奖及以上）首位完成人或省级及以上教学名师，请注明。],45.1pt)
    let decision(t,h)=outer(table(columns:(45pt,435.7pt),stroke:edge,inset:4pt,align:center+horizon,
      table.cell(breakable:false,t),table.cell(breakable:false,cell([单位负责人签字：　　　　　　　单位盖章#linebreak()　　　　　　　　　　　　　　#dd],h - 8pt))))
    if category=="major" {decision([学#linebreak()校#linebreak()意#linebreak()见],137.9pt)}
    decision([项#linebreak()目#linebreak()验#linebreak()收#linebreak()组#linebreak()织#linebreak()单#linebreak()位#linebreak()意#linebreak()见],258.5pt)
  }
  br();text(size:16pt)[附件：];v(40pt);cent(text(font:zh-serif,weight:"bold")[本科教学改革研究项目结题验收报告附件],22pt)
  v(19pt);[项目名称：#w(title,363pt)];parbreak()
  [项目类别：#kind　　　　项目编号：#w(pv("code"),185pt)];parbreak()
  [附件目录：（收录能够反映项目研究质量和水平的论文、奖励、报道、应用范围及成效证明等支撑或旁证材料）]
  if (slots.at("bibliography",default:none) not in (none,[],[ ])) {render-bib(slots.bibliography)}
  body("appendix")
}

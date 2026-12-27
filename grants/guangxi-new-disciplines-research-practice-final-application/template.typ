#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  show std.heading: set text(size:12pt)
  let blind=meta.is_blind
  let plain(k)={let s=meta.at(k,default:"");if s==none {""} else {s}}
  let pv(k)=if blind {""} else {plain(k)}
  let strip(s)=s.replace("｜","|").split("|")
  let part(s,i)=s.at(i,default:"")
  let value(s,i)=part(strip(s),i)
  let rows(s)=s.split("\n").filter(x=>x!="").map(strip)
  let authors=if blind {()} else {meta.authors}
  let leader=authors.at(0,default:(:))
  let aff(u)=u.at("affiliation_list",default:()).map(a=>a.name).join("；")
  let school=if pv("unit")=="" {aff(leader)} else {pv("unit")}
  let cat=plain("category_code")
  let slot(k)=slots.at(k,default:[])
  let br()=pagebreak(weak:true)
  let lc(h,z)=grid(columns:(0pt,1fr),align:center+horizon,box(height:h),z)
  let caption(s)=block(height:31pt,above:0pt,below:0pt,pad(left:20pt,text(font:zh-sans,size:15pt,weight:"bold",s)))
  set document(title:meta.title,author:authors.map(a=>a.name))
  set text(font:zh-serif,size:12pt,lang:"zh",overhang:false,top-edge:1em,bottom-edge:0pt)
  set par(leading:6pt,spacing:6pt)
  let finance-folio=state("finance-folio",false)
  set page(paper:"a4",margin:(left:79.2pt,right:73.7pt,top:101pt,bottom:92pt),
    footer:context {let f=finance-folio.get();pad(right:if f {31pt} else {13pt},align(right,move(dy:if f {-1pt} else {0pt},text(font:latin-serif,size:11pt)[— #counter(page).display("1") —])))})
  let w(s,width)=context {
    for q in (if s==none {""} else {str(s)}).matches(regex("[!-~]+|[^!-~]+")) {
      let t=q.text
      if t.match(regex("^[!-~]+$"))==none or measure(text(t)).width<=width {text(t)} else {
        let a=""
        for c in t.clusters() {if a!="" and measure(text(a+c)).width>width {text(a);linebreak();a=c} else {a+=c}}
        text(a)
      }
    }
  }
  let cv(f)={
    text(font:zh-sans,size:16pt)[附件 3];v(44pt*f)
    align(center,text(size:22pt,weight:"bold")[广西新#if cat=="" {h(19pt)} else {cat}科研究与实践项目#linebreak()结题申请表])
    v(130pt*f)
    pad(left:37.7pt,right:74pt,{
      set text(font:zh-sans,size:16pt)
      for (a,b,c) in (([项目名称],meta.title,[]),([项目负责人],leader.at("name",default:""),[]),([承担单位],school,if blind {[]} else {[（盖章）]}),([填报日期],pv("submit"),[])) {
        grid(columns:(99pt,1fr),align:left+bottom,a,block(width:100%,above:0pt,below:0pt,inset:(bottom:3pt),stroke:(bottom:.65pt),{
          if b=="" and c==[] {box(height:16pt)} else {w(b,224pt);c}
        }));v(33pt*f)
      }
    })
  }
  context {
    let z=calc.max(0pt,measure(block(width:227pt,text(size:16pt,meta.title))).height - 26pt)+calc.max(0pt,measure(block(width:227pt,text(size:16pt,school))).height - 26pt)
    let fit(l:0.0,h:1.0,n:9)={let f=(l+h)/2;if n==0 {l} else if measure(block(width:441pt,cv(f))).height < 628pt - calc.min(95pt,z) {fit(l:f,h:h,n:n - 1)} else {fit(l:l,h:f,n:n - 1)}}
    cv(fit())
  }
  br()
  caption([一、基本信息表])
  let abs=slot("abstract")
  table(columns:(82.4pt,118pt,98pt,143pt),inset:3pt,stroke:.55pt,align:center+horizon,
    lc(18pt,[项目名称]),table.cell(colspan:3,w(meta.title,350pt)),
    lc(77pt,[摘要]),table.cell(colspan:3,align:left+top,abs),
    lc(27.5pt,[项目编号]),w(pv("code"),110pt),[申报指南编号及信息],w(plain("guide"),135pt),
    lc(27.5pt,[实践起始时间]),w(plain("begin"),110pt),[实践结束时间],w(plain("end"),135pt))
  let li=pv("lead_info")
  table(columns:(21.7pt,78pt,61pt,40pt,44pt,37pt,38pt,65pt,57.7pt),inset:3pt,stroke:.55pt,align:center+horizon,
    table.cell(rowspan:4,[项目负责人]),lc(17pt,[姓　名]),w(leader.at("name",default:""),53pt),[性别],w(value(li,0),37pt),[民族],w(value(li,1),32pt),[出生年月],w(value(li,2),50pt),
    lc(13pt,[职称]),table.cell(colspan:3,w(value(li,3),126pt)),table.cell(colspan:2,[最后学历]),table.cell(colspan:2,w(value(li,4),112pt)),
    lc(13pt,[所在单位]),table.cell(colspan:3,w(school,126pt)),table.cell(colspan:2,[行政职务]),table.cell(colspan:2,w(value(li,5),112pt)),
    lc(23pt,[联系电话]),table.cell(colspan:3,w(value(li,6),126pt)),table.cell(colspan:2,[E－mail]),table.cell(colspan:2,w(value(li,7),112pt)))
  let member=rows(pv("team_info"))
  let tails=pv("private_last4").split("\n").map(s=>if s.match(regex("^[0-9A-Za-z]{4}$"))==none {""} else {s})
  let dims=(26pt,49pt,46pt,42pt,63pt,70pt,123.7pt)
  let header=([序号],[姓名],[职称],[最后学历],[所在单位],[身份证号码后 4 位],[主要完成工作])
  let teamrow(i)={
    let u=authors.at(i,default:(:));let z=member.at(i,default:())
    let col=(if i < 6 or authors.len()>0 {str(i+1)} else {"…"},u.at("name",default:""),part(z,0),part(z,1),aff(u),if i < authors.len() {part(tails,i)} else {""},part(z,2))
    range(7).map(j=>table.cell(breakable:false,align:center+horizon,if j==0 {lc(16pt,w(col.at(j),dims.at(j) - 6pt))} else {w(col.at(j),dims.at(j) - 6pt)}))
  }
  table(columns:(21.7pt,..dims),inset:3pt,stroke:.55pt,align:center+horizon,
    table.header(repeat:true,table.cell(rowspan:2,[项目组成员]),
      ..([总人数],[高级],[中级],[初级],[博士],[硕士],[本科]).enumerate().map(((i,s)) =>lc(38pt,[#s#linebreak()#w(value(pv("team_stats"),i),dims.at(i) - 6pt)])),
      ..header.map(s=>lc(28pt,s))),
    ..range(if authors.len()==0 {7} else {authors.len()}).map(i=>([],..teamrow(i))).flatten(),
    if blind {table.cell(colspan:8,[]) } else {table.cell(colspan:8,align:left+top,inset:5pt,breakable:false,{
      [项目负责人（签名）：];v(24pt);align(center)[年　　　月　　　日]
    })},
    if blind {table.cell(colspan:8,stroke:none,[])} else {
      table.cell(colspan:8,align:left,stroke:none,inset:(x:0pt,y:1pt),breakable:false,
        text(font:zh-fangsong,size:14pt)[注：外籍人员填写护照号码后 4 位。该信息将不对外显示。])
    })
  let area(h,p,z,n)={
    br();caption(h)
    block(width:100%,inset:5pt,stroke:.55pt,above:0pt,below:0pt,breakable:true,context {
      let c=if measure(block(width:432pt,z)).height < 1pt {p} else {z}
      c
      let sz=measure(block(width:432pt,c)).height
      if sz < n {v(n - sz)}
    })
  }
  let impl={slot("body"); if (slots.at("bibliography",default:none) not in (none,[],[ ])) {render-bib(slots.bibliography)}}
  area([二、项目实施情况],[　　本项目实施整体情况，包括项目具体方案、实施过程、实施对象等。具体可填写以下几个方向：#linebreak()　　1.具体方案。#linebreak()　　2.实施过程。#linebreak()　　3.实施对象。#linebreak()　　......],impl,599pt)
  area([三、项目成效],[　　项目在解决问题、提升人才培养质量等方面取得的成效，取得的教学实践成果和理论成果，在实践和理论方面的特色及创新点，项目成果实际推广应用情况及校内外评价等。具体可填写以下几个方向：#linebreak()　　1.取得的主要成效。#linebreak()　　2.成果主要内容。#linebreak()　　3.实践效果。#linebreak()　　4.特色及创新点。#linebreak()　　5.应用推广情况。#linebreak()　　6.校内外评价。#linebreak()　　.......],slot("effects"),584pt)
  br();caption([四、成果清单])
  let ach=rows(pv("achievement_rows"))
  let cols=(25pt,107pt,56pt,56pt,64pt,58pt,36pt,36pt)
  pad(left:2.4pt,{
    table(columns:cols,inset:3pt,stroke:.55pt,align:center+horizon,
      table.header(repeat:true,..([序号],[成果名称],[期刊名称/出版社名称],[作者],[发表时间/出版时间],[实践成果/理论成果],[成果种类],[备注]).map(s=>lc(48pt,s))),
      ..range(if ach.len()==0 {9} else {ach.len()}).map(i=>range(8).map(j=>table.cell(breakable:false,
        if j==0 {lc(12.5pt,w(part(ach.at(i,default:()),j),cols.at(j) - 6pt))} else {w(part(ach.at(i,default:()),j),cols.at(j) - 6pt)}))).flatten(),
      table.cell(colspan:8,align:left+top,inset:6pt,{
        [项目预期成果完成情况];v(14pt);let a=plain("completion")
        [　全部完成（#if a=="all" {[✓]}）部分完成（#if a=="partial" {[✓]}）];v(18pt)
        [　未完成或与预期成果有出入的具体情况];parbreak();w(plain("completion_detail"),421pt);v(25pt)
      }))
  })
  v(6pt)
  block(above:0pt,below:0pt,{set par(leading:4pt,spacing:4pt);text(font:zh-fangsong,size:14pt)[注：#linebreak()1. 每一项成果填写一行信息。#linebreak()2. 教改论文请填写刊载论文的期刊信息，包括期刊名称、作者、发表时间；公开出版的教材、著作，请填写出版社名称、作者、出版时间；其他成果无需填写期刊名称、作者、发表时间这3栏。#linebreak()3. “成果种类”一栏填写内容：#linebreak()实践成果：包括教学改革工作方案、人才培养方案或教学计划、教学大纲、教学设计、教材、教学资源、教学平台、视频、课件、教学软件、试题库、教学管理制度等。#linebreak()理论研究成果：包括教改论文、研究报告、著作等。#linebreak()4. 备注：教改论文刊载的期刊如属于桂教高教〔2024〕13号中界定的高质量期刊，请在此栏填写有关情况，例如北京大学图书馆“中文核心期刊”。其余成果无需填写此栏。]})
  if not blind {
    br()
    finance-folio.update(true)
    v(-24pt)
    pad(left:12.8pt,{
      caption([五、项目经费使用情况])
      let e=rows(pv("expense_rows"))
      let n=if e.len()==0 {5} else {e.len()}
      let f=pv("funds")
      table(columns:(91pt,74pt,87pt,159pt),inset:4pt,stroke:.55pt,align:center+horizon,
        table.cell(rowspan:2,[项目经费总额#linebreak()（万元）]),w(value(f,0),66pt),lc(28pt,[学校资助经费（万元）]),w(value(f,1),150pt),
        [],lc(28pt,[其他自筹经费（万元）]),w(value(f,2),150pt),
        table.cell(rowspan:n+2,[项目支出明细]),table.cell(colspan:2,[支出科目]),[金额],
        ..range(n).map(i=>{let a=e.at(i,default:());(table.cell(colspan:2,breakable:false,lc(16pt,w(part(a,0),150pt))),table.cell(breakable:false,w(part(a,1),150pt))) }).flatten(),
        table.cell(colspan:2,[合计]),w(pv("expense_total"),150pt),
        table.cell(colspan:4,align:left+top,inset:8pt,{
          v(52pt);pad(left:186pt,[(管理部门盖章)：]);v(16pt);pad(left:186pt,[年　　　月　　　日])
        }))
    })
    v(21pt)
    block(width:100%,breakable:false,pad(left:10.7pt,{
      caption([六、学校审核意见])
      block(width:415pt,stroke:.55pt,inset:6pt,breakable:true,{
        [　　我校已对项目实施教学改革过程、取得成果、论文和著作发表信息的真实性进行审核。该项目已完成原定计划，达到结项要求，现申请予以结项。]
        v(87pt);pad(left:171pt,[(盖　　章)]);v(8pt);align(right)[年　　　月　　　日　　　]
      })
    }))
  }
}

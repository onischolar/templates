#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show std.heading: set text(size:13pt)
  let blind=meta.is_blind
  let get(k)={let x=meta.at(k,default:"");if x==none {""} else {x}}
  let pv(k)=if blind {""} else {get(k)}
  let split(s)=s.replace("｜","|").split("|")
  let nth(r,i)=r.at(i,default:"")
  let val(k,i)=nth(split(pv(k)),i)
  let people=if blind {()} else {meta.authors}
  let lead=people.at(0,default:(:))
  let leader=lead.at("name",default:"")
  let institution(a)=a.at("affiliation_list",default:()).map(x=>x.name).join("；")
  let units=if pv("school")=="" {institution(lead)} else {pv("school")}
  let title=meta.title
  let date(x)=if x=="" {"年　月　日"} else {x}
  let br()=pagebreak(weak:true)
  let tag(s,size:16pt)=text(font:zh-fangsong,size:size,s)
  let sign(label,x,date_x,step:30.3pt)=block(breakable:false,{
    set par(leading:0pt,spacing:0pt)
    pad(left:x, text(size:14pt,tracking:-1.2pt,label))
    v(step - 14pt)
    pad(left:date_x, text(size:14pt,("年","月","日").map(text).join(h(6.4pt))))
  })
  let minrow(k,z)=grid(columns:(0pt,1fr),align:center+horizon,box(height:k),z)
  let frame(z)=pad(left:-5.75pt,block(width:436.5pt,above:0pt,below:0pt,inset:(left:5.75pt,right:5pt,y:5pt),stroke:.55pt,z))
  let sealed(height,xx,width,yy,txt,p,coords)=pad(left:xx - 90pt,block(width:width,height:height,breakable:false,stroke:.55pt,above:0pt,below:0pt,{
    if txt!=none {pad(left:p, right:5pt, top:5pt,txt)}
    for (x,y,s,z) in coords {place(top + left, dx:x - xx,dy:y - yy - s,text(size:s,z))}
  }))
  let gap(k,z)=context {let h=measure(block(width:420pt,z)).height;if h < k {block(height:k - h)}}
  set document(title:title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(x:72pt,top:90pt,bottom:38pt),header:none,footer:none)
  set text(font:zh-fangsong,size:13pt,top-edge:1em,bottom-edge:0pt,overhang:false,lang:"zh")
  set par(leading:7pt,spacing:7pt)
  let wrap(s,width)=context {
    for q in (if s==none {""} else {s}).matches(regex("[!-~]+|[^!-~]+")) {
      let word=q.text
      if word.match(regex("^[!-~]+$"))==none or measure(text(word)).width <= width {text(word)} else {
        let run=""
        for x in word.clusters() {if run!="" and measure(text(run+x)).width > width {text(run);linebreak();run=x} else {run+=x}}
        text(run)
      }
    }
  }
  let cover(f)={
    v(33pt*f)
    align(center,text(font:zh-serif,size:22pt,weight:"bold",tracking:-1.5pt)[湖南省学位与研究生教育教学改革研究项目]);v(89.5pt*f)
    align(center,text(font:zh-serif,size:28pt,weight:"bold",("结","题","报","告","书").map(text).join(h(9.1pt))));v(135pt*f)
    for (i,(k,x)) in (("项目名称",title),("项目负责人",leader),("学校名称",units),("通讯地址",pv("address")),("联系电话",pv("phone")),("起止年月",pv("period"))).enumerate() {
      let x0=if i==1 {49.3pt} else {49.95pt}
      let w0=if i==1 {78.8pt} else {66.25pt}
      let w1=if i==1 {286.35pt} else {288pt}
      let name=if i==1 {text(tracking:-.4pt,k)} else {k.clusters().map(c=>box(width:14.8pt,text(c))).join(h(2.35pt))}
      pad(left:x0,grid(columns:(w0,w1),align:left+bottom,text(size:16pt,name),
        block(width:100%,stroke:(bottom:.55pt),above:0pt,below:0pt,inset:(bottom:2pt),{if x=="" {box(height:16pt)} else {wrap(x,w1 - 6pt)}})))
      v((if i==1 {22pt} else {20pt})*f)
    }
    v(63pt*f);align(center,text(size:16pt,tracking:-1.2pt)[湖南省人民政府学位委员会办公室制]);v(4pt*f)
    align(center,text(size:16pt)[填 表 日 期： #date(pv("submit"))])
  }
  context {
    let fit(l:0.0,h:1.0,n:10)={let f=(l+h)/2;if n==0 {l} else if measure(block(width:451pt,cover(f))).height < 704pt {fit(l:f,h:h,n:n - 1)} else {fit(l:l,h:f,n:n - 1)}}
    cover(fit())
  }
  br()
  set page(margin:(left:90pt,right:72pt,top:76pt,bottom:76pt),footer:pad(top:-7pt,right:18pt,align(center,text(font:latin-serif,size:9pt,context counter(page).display("1")))))
  counter(page).update(1)
  v(3.5pt);tag([一、基本情况])
  pad(left:-6.5pt,{
    set par(leading:4pt,spacing:4pt)
    let row(x)=minrow(35.5pt,x)
    let details=table(columns:(94.5pt,163pt,60pt,118.5pt),stroke:.55pt,inset:3pt,align:center+horizon,
      row([项目名称]),table.cell(colspan:3,wrap(title,344pt)),
      row([成果形式]),wrap(get("form"),154pt),[立项时间],wrap(date(val("dates",0)),108pt),
      row([完成时间]),wrap(date(val("dates",1)),154pt),[鉴定时间],wrap(date(val("dates",2)),108pt),
      row([是否通过鉴定]),table.cell(colspan:3,[]))
    let data=pv("members").split("\n").map(split)
    let filled=calc.max(people.len(),if pv("members")=="" {0} else {data.len()})
    let caps=(minrow(40.3pt,[序#linebreak()号]),[姓 名],[性别],[年龄],[职称],[工作单位],[签 名])
    let roster(n,continuing:false)=table(columns:(35pt,30pt,59.5pt,44.5pt,44.5pt,44.5pt,115pt,63pt),stroke:.55pt,inset:3pt,align:center+horizon,
      ..(if not continuing {(table.cell(rowspan:n+1,[项#linebreak()目#linebreak()主#linebreak()要#linebreak()研#linebreak()究#linebreak()人#linebreak()员]),..caps)} else {(table.header(repeat:true,[研究#linebreak()人员],..caps),)}),
      ..range(n).map(i=>{
        let a=people.at(i,default:(:));let x=data.at(i,default:())
        (..(if not continuing {()} else {([],)}),minrow(27.5pt,str(i+1)),wrap(a.at("name",default:""),53pt),wrap(nth(x,0),38pt),wrap(nth(x,1),38pt),wrap(nth(x,2),38pt),wrap(if nth(x,3)=="" {institution(a)} else {nth(x,3)},106pt),[])
      }).flatten())
    context {
      let base=measure(block(width:437pt,details)).height
      let fits(n)=base+measure(block(width:437pt,roster(n))).height < 643pt
      let n=if filled==0 {12} else if filled>=12 {filled} else {range(filled,13).filter(fits).at(-1,default:filled)}
      grid(columns:(1fr,),row-gutter:0pt,details,roster(n,continuing:n>12 or not fits(n)))
    }
  })
  br();v(4pt);tag([二、研究成果简介],size:15pt);v(.55pt)
  frame({
    [内容提示：该项目研究的目的、意义；研究成果的主要内容、重要观点或对策建议；教学改革方案和实践过程；成果的学术价值、实践意义和社会影响；研究成果和研究方法的特色和重要建树等。该栏目限定在 3000 字左右。];parbreak()
    let o=slots.at("overview",default:[]);o;gap(546.2pt,o)
  })
  br();v(4pt);tag([三、项目研究总结报告],size:15pt);v(.55pt)
  frame({
    [内容提示：预定计划执行情况，项目研究和实践情况，研究工作中取得的主要成绩和收获，研究工作有哪些不足，有哪些问题尚需深入研究，研究工作中的困难、问题和建议。];parbreak()
    let report={slots.body;if slots.at("bibliography",default:none) not in (none,[]) {render-bib(slots.bibliography)}};report;gap(566.2pt,report)
  })
  br();v(4pt);tag([四、经费使用情况]);v(-.45pt)
  {
    set text(size:14pt)
    grid(columns:(1fr,),row-gutter:0pt,
      frame({set par(leading:15pt,spacing:15pt);[经费合计 #wrap(val("fund",0),95pt) 元，其中，省教育厅（或部委）拨款 #wrap(val("fund",1),95pt) 元，学校配套资助 #wrap(val("fund",2),95pt) 元，其他自筹经费 #wrap(val("fund",3),95pt) 元。];v(8pt)}),
      frame({set par(leading:15pt,spacing:15pt);[经费支出情况：];parbreak();let z=slots.at("expenses",default:[]);if not blind {z;gap(475.3pt,z);sign([学校盖章],332.3pt,359.75pt);v(2.7pt)} else {gap(481pt,[])}}))
  }
  if not blind {
    br();v(4pt);tag([五、学校审核意见]);v(-.45pt)
    let d14=("年","月","日").map(text).join(h(6.4pt))
    let d15=("年","月","日").map(text).join(h(7.38pt))
    sealed(640.55pt,84.25pt,436.5pt,102.55pt,text(size:14pt)[内容提示：项目主持人所在学校对结题的意见，包括对项目研究工作和研究成果的评价等。],5.75pt,(
      (408.6pt,700.55pt,14pt,text(tracking:-1.2pt)[学校负责人签章]),(449.2pt,740.55pt,14pt,d14)
    ))
    br();v(4pt);tag([六、专家结题审核意见]);v(-.45pt)
    sealed(273.2pt,89.65pt,431.1pt,102.55pt,text(size:15pt)[内容提示：专家组对项目研究的任务、目标、方法和研究成果水平等进行评价。],10.35pt,(
      (333.55pt,338.3pt,15pt,text(tracking:-1.2pt)[专家组组长签名：]),(436pt,368.6pt,15pt,d15)
    ))
    v(31.55pt);tag([七、省教育厅对结题的意见]);v(-.45pt)
    sealed(289.3pt,89.65pt,431.1pt,436.85pt,none,0pt,(
      (175.32pt,688.15pt,14pt,text(tracking:-1.2pt)[湖南省教育厅（盖章）]),(192.45pt,718.45pt,14pt,d14)
    ))
  }
}

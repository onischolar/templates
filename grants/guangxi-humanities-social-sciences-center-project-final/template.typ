#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  show std.heading: set text(size:12pt)
  let blind=meta.is_blind
  let g(k)={let s=meta.at(k,default:"");if s==none {""} else {s}}
  let p(k)=if blind {""} else {g(k)}
  let all=if blind {()} else {meta.authors}
  let lead=all.at(0,default:(:))
  let team=all.slice(calc.min(1,all.len()))
  let name(a)=a.at("name",default:"")
  let aff(a)=a.at("affiliation_list",default:()).map(a=>a.name).join("；")
  let unit=if p("unit")=="" {aff(lead)} else {p("unit")}
  let center-name=[广西人文社会科学发展研究中心]
  let br()=pagebreak(weak:true)
  let td(n,x)=table.cell(colspan:n,x)
  let cell(h,x)=grid(columns:(0pt,1fr),align:horizon,box(height:h),x)
  let vtxt(s,skip:0pt)={
    let cs=s.clusters();for (i,n) in cs.enumerate(){[ #n ];if i+1 < cs.len(){linebreak();if skip>0pt {v(skip)}}}
  }
  let fld(s,width)=context {
    for y in (if s==none {""} else {str(s)}).matches(regex("[!-~]+|[^!-~]+")) {
      let t=y.text
      if t.match(regex("^[!-~]+$"))==none or measure(text(t)).width<=width {text(t)} else {
        let a=""
        for c in t.clusters(){if a!="" and measure(text(a+c)).width>width {text(a);linebreak();a=c}else{a+=c}}
        text(a)
      }
    }
  }
  let rows(s)=s.replace("｜","|").split("\n").filter(x=>x!="")
  let hd(t)=block(above:0pt,below:5pt,pad(left:6pt,text(font:zh-sans,size:16pt,t)))
  let signed(c,x:244pt,font:zh-serif) = pad(left:x,text(font:font,size:12pt,c))
  let fill(lines,s,w)={
    let a=rows(s)
    for i in range(calc.max(lines,a.len())){
      let q=fld(a.at(i,default:""),w)
      block(width:100%,stroke:(bottom:.45pt),above:0pt,below:0pt,cell(26pt,q))
    }
  }
  set document(title:meta.title,author:all.map(name))
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt,overhang:false)
  set par(leading:10pt,spacing:10pt)
  set page(paper:"a4",margin:(top:74pt,bottom:76pt,left:71pt,right:65pt),footer:context {
    let n=counter(page).get().first()
    align(center,pad(left:12pt,text(font:latin-serif,size:9pt,str(n))))
  })
  let cv(f)={
    pad(left:6pt,image("center-mark.png",width:224pt, alt: "广西人文社会科学发展研究中心标志及全名"))
    v(102pt*f);align(center,text(font:zh-sans,size:26pt)[项目鉴定结项审批书]);v(105pt*f)
    pad(left:36pt,right:23pt,{
      set text(font:zh-fangsong,weight:"bold",stroke:.32pt + black,size:16pt)
      let cat=g("project_type")
      grid(columns:(82pt,1fr),gutter:5pt,align:left+horizon,[项目类别],align(center,{
        for (i,(k,s)) in (("research","科学研究工程项目"),("service","“人文强桂”社会服务行动工程项目"),("thinktank","智库成果培育工程项目")).enumerate() {
          if i>0{v(14pt*f)}
          if cat==k {[☑]} else {[□]};text(s)
        }
      }))
      v(45pt*f)
      for (l,s) in (([项目编号],p("number")),([项目名称],meta.title),([项目负责人],name(lead)),([所在单位],unit),([填表日期],if p("date")=="" {"　年　 月　 日"} else {p("date")})){
        grid(columns:(97pt,1fr),align:left+bottom,l,if s=="" {line(length:10pt,stroke:.45pt)} else {fld(s,291pt)})
        v(16pt*f)
      }
    })
    v(45pt*f)
    align(center,{center-name;v(6pt);[2025 年 1 月制]})
  }
  context {
    let fit(l:0.0,h:1.0,n:10)={let f=(l+h)/2;if n==0 {l} else if measure(block(width:459pt,cv(f))).height < 686pt {fit(l:f,h:h,n:n - 1)} else {fit(l:l,h:f,n:n - 1)}}
    cv(fit())
  }
  br()
  if not blind {
    v(50pt);align(center,text(size:18pt,weight:"bold")[声　　明]);v(42pt)
    pad(left:6pt,right:7pt,{
      set text(size:14pt);set par(leading:24pt,spacing:24pt,first-line-indent:2em)
      [本申请鉴定结项的研究成果不存在知识产权争议；广西人文社会科学发展研究中心享有宣传介绍、推广应用本成果的权利，但保留作者的署名权。特此声明。]
      v(62pt);pad(left:248pt,[项目负责人（签章）#linebreak()年　月　日])
    })
    v(68pt)
  }
  align(center,text(size:18pt,weight:"bold")[填　表　须　知]);v(30pt)
  pad(left:6pt,right:6pt,{
    set text(size:14pt);set par(leading:13pt,spacing:13pt,first-line-indent:2em)
    [一、本表适用于广西人文社会科学发展研究中心各类别项目（含科学研究工程项目、“人文强桂”社会服务行动工程项目、智库成果培育工程项目等）鉴定结题申请。]
    parbreak();[二、请按照有关规定认真如实地填写表内栏目。所填栏目不够用时可加附页。]
    parbreak();[三、《鉴定结项审批书》报送 1 份（A4 纸双面印制，于左侧装订），并附 1 套项目结题材料。以上所有材料均须发送电子版至 #text("gxwkzx@gxnu.edu.cn")。]
  })
  br();hd([一、数据表])
  block(above:0pt,below:0pt,stroke:.7pt,context {
    set text(size:12pt)
    table(columns:(95pt,1fr),inset:0pt,stroke:(x,y)=> (left:if x==0 {none} else {.55pt},right:none,bottom:if y==2 {none} else {.55pt},top:none),
      align:center+horizon,cell(32pt,[项目名称]),pad(x:5pt,fld(meta.title,350pt)),
      [项目负责人主要#linebreak()结项成果名称],fill(3,p("outcomes"),352pt),
      [项目负责人依托#linebreak()本项目所获得的#linebreak()纵横向科研项目#linebreak()名称],fill(3,p("related"),352pt))
    table(columns:(32pt,62pt,140pt,56pt,169pt),inset:(x:4pt,top:2pt,bottom:6.5pt),stroke:.55pt,align:center+horizon,
      td(5,cell(36pt,[项目负责人及课题组主要成员简况])),
      table.cell(rowspan:2,vtxt("项目负责人")),cell(29pt,[姓　名]),fld(name(lead),132pt),[所在单位],fld(unit,161pt),
      cell(28pt,[联系电话]),fld(p("tel"),132pt),[E-mail],fld(p("email"),161pt))
    let cp=(32pt,62pt,197pt,38pt,130pt)
    let extra=rows(p("team"))
    let title-h=measure(block(width:350pt,fld(meta.title,350pt))).height
    let title-reserve=calc.max(0pt,title-h - 32pt)
    let extra-public-height=calc.max(0,rows(p("outcomes")).len() - 3)+calc.max(0,rows(p("related")).len() - 3)
    let blanks=calc.max(1,8 - int(calc.ceil(title-reserve / 29pt)) - extra-public-height)
    let n=if team.len()==0 {blanks} else {team.len()}
    table(columns:cp,inset:(x:4pt,top:2pt,bottom:6.5pt),stroke:.55pt,align:center+horizon,
      table.header(repeat:true,table.cell(inset:(x:1pt,top:1pt,bottom:5.5pt),text(size:10.5pt)[项目#linebreak()组主要#linebreak()成员]),[姓名],[工作单位],[职称],[承担任务]),
      ..range(n).map(i=>{
        let a=team.at(i,default:(:));let e=extra.at(i,default:"").split("|")
        ([],cell(21pt,fld(name(a),54pt)),fld(aff(a),189pt),fld(e.at(0,default:""),30pt),fld(e.at(1,default:""),122pt))
      }).flatten())
  })
  pad(left:17pt,top:6pt,text(font:zh-kai)[注：课题组主要成员按成果（计划）出版或发表时的实际署名顺序填写。])
  br();hd([二、总结报告])
  let sig=[项目负责人（签章）：#linebreak()年　月　日]
  let join-bib-signature=not blind and slots.at("bib_entries",default:()).len()>0
  let report={
    slots.at("body",default:[])
    if slots.bibliography not in (none,[],[ ]){
      if join-bib-signature {
        let entries=slots.bib_entries
        render-bib(slots.at("bib_manual", default: none))
        set par(first-line-indent:0pt)
        context grid(columns:(auto,1fr),column-gutter:.5em,row-gutter:par.spacing,
          ..entries.enumerate().map(((i,e))=>{
            let target=e.at("target",default:none)
            let entry=if target==none{par(e.body)}else{[#par(e.body)#label(target)]}
            (e.label,if i==entries.len()-1 {grid.cell(breakable:false,block(breakable:false,{
              entry
              align(right,block(width:217pt,text(font:zh-fangsong,size:12pt,sig)))
            }))}else{entry})
          }).flatten())

      } else {render-bib(slots.bibliography)}
    }
  }
  block(breakable:true,width:100%,above:0pt,below:0pt,stroke:.6pt,inset:6pt,context {
    set text(size:12pt);set par(leading:10pt,spacing:10pt)
    text(font:zh-sans)[主要内容提示：]
    parbreak();[（一）预期计划执行情况；预期成果和内容的完成情况；学术价值和应用价值；不足和问题；尚需深入研究的问题]
    parbreak();[（二）依托本项目所获得的纵横向科研项目情况（到位经费、相关研究进展、成果推介等）]
    parbreak();[（三）智库成果的采纳、批示情况、社会影响力等]
    v(12pt);report
    let h=measure(block(width:447pt,report)).height
    if h < 440pt{v(440pt - h)}
    if not blind and not join-bib-signature {block(breakable:false,signed(sig,x:230pt,font:zh-fangsong))}
  });v(14pt);pad(left:18pt,[本栏可加页。])
  br();hd([三、项目完成情况])
  let completion=rows(g("contract"));let ds=(36pt,151pt,151pt,74pt,71pt)
  pad(left:-17pt,table(columns:ds,align:center+horizon,inset:5pt,stroke:.55pt,
    table.header(repeat:true,cell(43pt,[序号]),text(size:10.5pt)[合同约定的结项要求],text(size:10.5pt)[项目已完成情况],text(size:10.5pt)[是否完成#linebreak()合同预期目标],text(size:10.5pt)[备注]),
    ..range(calc.max(5,completion.len())).map(i=>{
      let a=completion.at(i,default:"").split("|")
      (cell(34pt,str(i+1)),..range(4).map(j=>fld(a.at(j,default:""),ds.at(j+1) - 10pt)))
    }).flatten()))
  if not blind {
    v(40pt);block(breakable:false,{hd([四、所在单位审核意见])
    block(width:100%,breakable:false,stroke:.6pt,inset:6pt,{
      set par(leading:17pt,spacing:17pt,first-line-indent:2em)
      [经审核，课题组的研究工作和自我管理已符合广西人文社会科学发展研究中心项目管理的有关规定；填报的主要成果是在项目研究期间完成，与项目研究主题有直接联系，信息属实；最终成果的形式和内容符合预期研究目标，引文、注释和参考文献规范；经费使用属实合理。]
      parbreak();[同意申请结项鉴定。]
      v(24pt);signed([单位盖章#linebreak()负责人（签章）#linebreak()年　月　日])
    })
    }); br();hd([五、广西人文社会科学发展研究中心审核审批意见])
    block(width:100%,breakable:false,stroke:.6pt,inset:7pt,{
      v(232pt);signed([单位盖章#linebreak()年　月　日],x:277pt);v(14pt)
    })
  }
}

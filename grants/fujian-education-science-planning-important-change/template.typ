#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let blind=meta.is_blind
  let get(k)={let v=meta.at(k,default:"");if v==none {""} else {v}}
  let priv(k)=if blind {""} else {get(k)}
  let slot(k)=slots.at(k,default:[])
  let split(s)=s.replace("｜","|").split("|")
  let at(r,i)=r.at(i,default:"")
  let rows(k)=get(k).split("\n").filter(x=>x!="").map(split)
  let authors=if blind {()} else {meta.authors}
  let owner=authors.at(0,default:(:))
  let name=owner.at("name",default:"")
  let unit(a)=a.at("affiliation_list",default:()).map(o=>o.name).join("；")
  let edge=.55pt
  let folio=context {move(dy:3.7pt,pad(left:135.6pt,text(font:latin-sans,size:12pt,str(counter(page).get().first()))))}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(left:90.1pt,right:73.4pt,top:72pt,bottom:72pt),header:none,footer:folio,footer-descent:12%)
  set text(font:zh-sans,size:12pt,top-edge:1em,bottom-edge:0pt,overhang:false,lang:"zh")
  set par(leading:10.05pt,spacing:10.05pt,justify:false)
  let wrap(s,w)=context {
    for m in (if s==none {""} else {s}).matches(regex("[!-~]+|[^!-~]+")) {
      let a=m.text
      if a.match(regex("^[!-~]+$"))==none or measure(text(a)).width <= w {text(a)} else {
        let b=""
        for c in a.clusters() {if b!="" and measure(text(b+c)).width > w {text(b);linebreak();b=c} else {b+=c}}
        text(b)
      }
    }
  }
  let bold(t)=text(weight:"bold",t)
  let cell(t,h,al:center)=grid(columns:(0pt,1fr),align:al+horizon,box(height:h),t)
  let label(t)=block(width:100%,above:0pt,below:0pt,align(center,text(size:14pt,t)))
  let full(t)=pad(left:-16.7pt,block(width:448.5pt,above:0pt,below:0pt,t))
  let head=split(priv("lead_info"))
  v(10pt)
  text(size:18pt)[附件 1]
  v(40pt)
  block(width:414.8pt,above:0pt,below:0pt,align(center,text(size:18pt)[福建省教育科学规划课题重要事项变更申请表]))
  v(30pt)
  full(table(columns:(76.2pt,69.7pt,93.2pt,92.8pt,45.7pt,70.9pt),stroke:edge,inset:3pt,align:center+horizon,
    cell(bold([课题名称]),42.3pt),table.cell(colspan:5,wrap(meta.title,365pt)),
    cell(bold([立项#linebreak()批准号]),38.6pt),wrap(priv("code"),61.7pt),bold([立项级别]),wrap(get("level"),84.8pt),
    bold([立项#linebreak()年份]),[#wrap(get("year"),45pt)　年]))
  full(table(columns:(76.15pt,69.75pt,93.15pt,92.85pt,116.6pt),stroke:edge,inset:3pt,align:center+horizon,
    table.cell(rowspan:4,bold([课题#linebreak()负责人])),
    cell([姓名],25.75pt),[职称],[职务],[工作单位],
    cell(wrap(name,61pt),25.75pt),wrap(at(head,0),85pt),wrap(at(head,1),84pt),table.cell(align:left+top,wrap(if at(head,2)=="" {unit(owner)} else {at(head,2)},108pt)),
    table.cell(colspan:3,cell([联系地址],26pt)),cell([联系电话],26pt),
    table.cell(colspan:3,align(left,cell(wrap(at(head,3),246pt),27.5pt,al:left))),cell(wrap(at(head,4),108pt),27.5pt)))
  let old=if blind {()} else {rows("before")}
  let new=if blind {()} else if get("after")!="" {rows("after")} else {authors.map(a=>(a.name,unit(a)))}
  let reasons=if blind {()} else {priv("member_reason").split("\n")}
  let m=calc.max(10,old.len(),new.len(),reasons.len())
  full(table(columns:(23.5pt,52.7pt,89.4pt,23.4pt,50.1pt,92.8pt,116.6pt),stroke:edge,inset:3pt,align:center+horizon,
    table.header(repeat:false,
      table.cell(colspan:7,cell(text(size:14pt)[一、课题组成员变更],22.9pt)),
      table.cell(colspan:3,cell([变更前（与立项证书一致）],24pt)),table.cell(colspan:3,[变更后]),
      table.cell(rowspan:2,[变更理由]),
      [排#linebreak()序],[姓名],[工作单位],[排#linebreak()序],[姓名],[工作单位]),
    ..range(m).map(i=>{
      let a=old.at(i,default:());let b=new.at(i,default:())
      let structural=(cell(str(i+1),22.85pt),wrap(at(a,0),44pt),wrap(at(a,1),80pt),str(i+1),wrap(at(b,0),42pt),wrap(at(b,1),84pt))
      (..structural,table.cell(align:left+top,pad(right:6pt,{
        wrap(reasons.at(i,default:""),102pt)
        if i==0 {slot("body")}
      })))
    }).flatten()))
  full(table(columns:(76.2pt,372.3pt),stroke:edge,inset:3pt,align:center+horizon,
    table.cell(colspan:2,cell(text(size:14pt)[二、课题负责人工作单位变更],23.2pt)),
    cell(bold([变更前]),21.2pt),wrap(priv("old_unit"),363pt),
    cell(bold([变更后]),22.6pt),wrap(priv("new_unit"),363pt),
    cell(bold([变更#linebreak()理由]),43.5pt),table.cell(align:left+top,pad(right:7pt,wrap(priv("unit_reason"),355pt)))))
  {
    let signature(t,h)=cell({
      if t {align(left)[课题负责人签字：　　　　　];v(27pt)}
      align(right)[单位（盖章）：　　　　　#linebreak()　　　年　　月　　日]
    },h,al:left)
    full(table(columns:(76.2pt,372.3pt),stroke:edge,inset:3pt,align:center+horizon,
      table.header(repeat:false,table.cell(colspan:2,cell(text(size:14pt)[三、审核审批意见],21.7pt))),
      table.cell(breakable:false,bold([课题负责人#linebreak()原工作单位#linebreak()意见#linebreak()（未变更不填）])),table.cell(breakable:false,signature(true,109.7pt)),
      table.cell(breakable:false,bold([课题负责人#linebreak()现工作单位#linebreak()意见])),table.cell(breakable:false,signature(true,109.7pt)),
      table.cell(breakable:false,bold([课题推荐#linebreak()单位审核#linebreak()意见])),table.cell(breakable:false,signature(false,109pt)),
      table.cell(breakable:false,bold([福建省教育#linebreak()科学规划领#linebreak()导小组办公#linebreak()室审批意见])),table.cell(breakable:false,signature(false,122.2pt))))
  }
  v(9pt)
  {
    set text(size:10.5pt);set par(leading:8.8pt,spacing:8.8pt,first-line-indent:18pt)
    [#bold([备注：])1.各推荐单位负责汇总、审核本地区（系统/学校/单位）课题变更申请，在集中受理时间内，统一报送至省教科规划办。2.本表双面打印，纸质一式两份报送；电子版申请表（WORD 版）发送至邮箱：#text("fjjkghb@vip.163.com")。3.联系电话：0591—87834693；地址：福州市鼓楼区五四路 217 号电教大楼 14 层省教科所教育发展研究室。]
  }
  if slots.at("bibliography",default:none) not in (none,[],[ ]) {render-bib(slots.bibliography)}
  slot("appendix")
}

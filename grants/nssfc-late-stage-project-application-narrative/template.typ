#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let blind=meta.at("is_blind",default:false)
  let val(k)=meta.at(k,default:"")
  let authors=if blind {()} else {meta.at("authors",default:())}
  let applicant=authors.at(0,default:(:))
  let nm(a)=a.at("name",default:"")
  let org(a)=a.at("affiliation_list",default:()).map(z=>z.name).dedup().join("；")
  let empty(x)=x in ("",none,[])
  let txt(sz,x,f:zh-serif,w:"regular")=text(font:f,size:sz,top-edge:sz,bottom-edge:0pt,weight:w,x)
  let center-line(sz,x,w:"regular")=align(center,txt(sz,x,w:w))
  let label(x)=block(width:100%,inset:(bottom:6pt),stroke:(bottom:.5pt),txt(16pt,x))
  let cat=(general:"一般项目",key:"重点项目")
  let pcat=cat.at(val("project_category"),default:"")
  let unit=if not empty(val("institution")) {val("institution")} else {org(applicant)}
  set document(title:meta.title,author:authors.map(nm))
  set text(font:zh-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"zh")
  set par(leading:6pt,spacing:6pt,justify:true,first-line-indent:(amount:21pt,all:true))
  set heading(numbering:"1.1")
  show std.heading: set text(size:12pt)
  show heading: set block(above:12pt,below:8pt,sticky:true)
  show table: set par(first-line-indent:0pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image): it => context {
    let line=text.size + par.leading
    if it.placement==none {set block(above:line, below:line);it}
    else {set place(clearance:calc.max(line.to-absolute(),place.clearance.to-absolute()));it}
  }
  if not blind {
    {
      set page(paper:"a4",margin:(left:89.85pt,right:74pt,top:88.1pt,bottom:86pt))
      set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
      align(right,table(columns:(54pt,106pt),inset:0pt,align:center+horizon,
        table.cell(rowspan:1,inset:(y:10.85pt),txt(10.5pt,[编号])),[]))
      v(58pt)
      center-line(24pt,[国家社科基金后期资助项目],w:"bold")
      v(38.4pt)
      center-line(24pt,[申    请    书],w:"bold")
      context {
        let lines=(( [成果名称],meta.title ),([项目类别],pcat),([学科分类],val("discipline")),([申 请 人],nm(applicant)),([责任单位],unit),([填表日期],val("date_filled")))
        let tall=measure(txt(16pt,meta.title)).width>297pt or measure(txt(16pt,unit)).width>297pt
        v(if tall {89pt} else {123pt})
        pad(left:22.55pt,right:7.3pt,grid(columns:(94.9pt,1fr),row-gutter:if tall{15pt}else{21.05pt},align:left+horizon,
          ..lines.map(pair=>(txt(16pt,pair.at(0)),label(pair.at(1)))).flatten()))
      }
      v(1fr)
      center-line(16pt,[全国哲学社会科学工作办公室])
      v(15.2pt)
      center-line(16pt,[2026 年 7 月制])
    }
  }
  {
    set page(paper:"a4",margin:(x:89.85pt,top:72pt,bottom:53.85pt),
      footer:align(center,text(size:9pt,font:latin-serif,top-edge:9pt,context counter(page).display("1"))))
    let people=authors.slice(calc.min(1,authors.len()))
    if people.len()>0 {
      set text(size:10.5pt,top-edge:10.5pt)
      block(above:2pt,below:8pt,sticky:true,txt(10.5pt,[本成果主要合作者]))
      table(columns:(13%,13%,15%,11%,10%,25%,13%),align:center+horizon,inset:(x:4pt,top:5.4pt,bottom:6pt),stroke:.55pt,
        table.header([姓名],[专业职务],[研究专长],[学历],[学位],[工作单位],[本人签名]),
        ..people.map(a=>(nm(a),a.at("position",default:""),a.at("specialization",default:""),a.at("education",default:""),a.at("degree",default:""),org(a),[])).flatten())
      pagebreak(weak:true)
    }
    block(above:8.5pt,below:44.9pt,sticky:true,txt(16pt,[三、申报成果介绍]))
    let narrative={
      block(inset:(left:0pt,right:0pt),[
        本成果主要内容（详写），主要观点，研究方法，学术创新，学术价值；存在问题和需要改进之处，未完成章节情况；下一步研究计划。凡在内容上与本人在研或已结项的各类国家级科研项目有较大关联的，须说明所申报成果与已承担项目的联系和区别。（此栏目不超过 4500 字）
      ])
      v(10pt)
      slots.body
      if not empty(slots.at("bibliography",default:[])) {render-bib(slots.bibliography)}
    }
    context {
      let h=measure(block(width:415.6pt,narrative)).height
      block(width:100%,height:if h < 550pt {648pt}else{auto},breakable:h >= 550pt,
        outset:(left:9pt,right:26pt),inset:(x:0pt,y:4pt),stroke:.5pt,narrative)
    }
  }
}

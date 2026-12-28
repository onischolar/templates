#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let oni-export-notice(en, zh, tw) = {
    let lang = meta.at("lang", default: "en-US")
    let code = meta.at("lang_code", default: "en")
    text(style:"italic", if lang in ("zh-TW","zh-HK","zh-Hant") { tw } else if code=="zh" { zh } else { en })
  }
  show: oni-academic-defaults
  show: oni-figures.with(layout:p=>{
    p.words
    if p.above{block(sticky:true,above:6pt,below:8pt,p.captions);p.body}
    else{p.body;block(above:6pt,below:6pt,p.captions)}
    if p.note!=none{block(above:3pt,align(left,p.note))}
    p.footnotes
  })
  let m(k,d:"")={let x=meta.at(k,default:d);if x in (none,""){d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let kind=m("scheme",d:"youth")
  let youth=kind=="youth"
  let stage=kind=="stage"
  let art=kind=="art"
  let training=kind=="training"
  let exchange=kind=="exchange"
  let part=m("document_part",d:"all")
  set document(title:m("title",d:"国家艺术基金项目论证"),author:())
  set page(paper:"a4",margin:(x:if stage{17.85mm}else{15.5mm},y:15mm),numbering:none)
  set text(font:zh-serif,size:if stage or youth{13pt}else{12.5pt},lang:"zh",region:"CN",top-edge:1em,bottom-edge:0pt)
  set par(leading:5pt,spacing:5pt,first-line-indent:2em,justify:true)
  set heading(numbering:none)
  show heading:set text(font:zh-sans,size:14pt,weight:"bold",top-edge:1em,bottom-edge:0pt)
  show heading:set block(sticky:true,above:9pt,below:6pt)
  show heading:set par(leading:5pt,spacing:4pt,first-line-indent:0pt,justify:false)
  show figure.caption:set par(leading:4pt,spacing:4pt,first-line-indent:0pt,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(align:left+top,inset:5pt)
  show table.cell:set par(leading:5pt,spacing:4pt,first-line-indent:0pt)
  let prompt(x)=block(width:100%,stroke:(left:.6pt,right:.6pt,top:.6pt),inset:6pt,{
    set par(first-line-indent:0pt,leading:3pt,spacing:0pt,justify:false)
    x
  })
  let field(h,c)=block(width:100%,stroke:.6pt,inset:6pt,breakable:true,{
    set par(first-line-indent:0pt,justify:false)
    text(weight:"bold",h)
    parbreak()
    if has(c){set par(first-line-indent:2em,justify:true);c}else{v(22mm)}
  })
  let schedule(h,k,headers,rows:2)={
    prompt(text(weight:"bold",h))
    if has(s(k)){
      show table:set table(stroke:.6pt)
      s(k)
    }else{
      table(columns:(1fr,1fr,1fr,1fr,1fr),stroke:.6pt,align:center+horizon,inset:5pt,
        table.header(..headers),..range(rows * 5).map(i=>[]))
    }
    v(6pt)
  }
  let phase(h,date-label,date,content-label,k)={
    prompt(text(weight:"bold",h))
    prompt([#date-label　#m(date)])
    field(content-label,s(k))
    v(5pt)
  }
  if part in ("all","argument"){
    heading(level:1,[三、项目论证])
    if stage{
      prompt([1. 申报项目的主题思想、内容简介、艺术特色和价值意义。])
      prompt([2. 申报项目的前期准备情况。])
      prompt([3. 完成申报项目的保障条件。限4000字以内])
    }else if exchange{
      prompt([1. 申报项目的主要内容、策划创意、艺术特色和价值意义。])
      prompt([2. 申报项目的前期准备情况。])
      prompt([3. 完成申报项目的保障条件。不超过4000字。])
    }else if art{
      prompt([1. 申报项目的主题思想、创作构思、艺术特色，以及创作作品数量、尺幅等相关信息。])
      prompt([2. 申报项目的价值和意义。])
      prompt([3. 申报项目的前期准备情况和已经取得的阶段性成果。])
      prompt([4. 申报项目的成果形式。不超过4000字。])
    }else if training{
      prompt([1. 申报项目的价值和意义。])
      prompt([2. 完成申报项目的设施条件、师资力量和工作方案。])
      prompt([3. 申报项目的前期准备情况。])
      prompt([4. 申报项目的成果形式。不超过4000字。])
    }else{
      prompt([1. 申报项目的主题思想、创作构思和艺术特色。])
      prompt([2. 申报项目的价值和意义。])
      prompt([3. 申报项目的前期准备情况和已经取得的阶段性成果。])
      prompt([4. 申报项目的成果形式。不超过4000字。])
    }
    block(width:100%,stroke:.6pt,inset:6pt,breakable:true,{
      if has(s("abstract")){s("abstract");parbreak()}
      if has(s("body")){s("body")}
      if has(s("bibliography")){
        render-bib(s("bibliography"),size:12pt,leading:5pt,entry-spacing:5pt)
      }
    })
  }
  if part in ("all","plan"){
    if part=="all"{pagebreak()}
    heading(level:1,if youth{[四、实施计划]}else{[五、实施计划]})
    grid(columns:(38mm,1fr,10mm,1fr),stroke:.6pt,inset:5pt,align:center+horizon,
      [项目实施周期],m("start_date"),[至],m("end_date"))
    v(5pt)
    if exchange{
      schedule([演出/展览计划],"phase-one",([演出/展览开始时间],[演出/展览结束时间],[演出/展览城市],[演出展览场次],[演出展览场馆]),rows:3)
      field([项目预期成果],s("phase-two"))
      field([网络演播/展览计划],s("phase-three"))
    }else if art{
      phase([第一阶段（前期准备）],[创作研讨论证会日期],"phase1_date",[具体实施内容],"phase-one")
      phase([第二阶段（作品创作）],[实施日期],"phase2_date",[具体实施内容],"phase-two")
      phase([第三阶段（成果展览）],[实施日期],"phase3_date",[项目预期成果],"phase-three")
    }else if training{
      phase([第一阶段（首期开班）],[实施日期],"phase1_date",[具体实施内容],"phase-one")
      schedule([第二阶段（培训计划）],"phase-two",([集中培训开始时间],[集中培训结束时间],[集中培训城市],[集中培训地点],[集中培训天数]))
      phase([第三阶段（结项验收）],[结项日期],"phase3_date",[项目预期成果],"phase-three")
      if has(s("curriculum")){field([课程安排],s("curriculum"))}
    }else if stage{
      phase([第一阶段（创作生产）],[实施日期],"phase1_date",[具体实施内容],"phase-one")
      if has(s("objectives")){field([预期目标],s("objectives"))}
      phase([第二阶段（剧目演出）],[首演日期],"phase2_date",[演出安排],"phase-two")
      phase([第三阶段（结项验收）],[结项日期],"phase3_date",[项目成果],"phase-three")
    }else{
      phase([第一阶段（创作生产）],[实施日期],"phase1_date",[具体实施内容],"phase-one")
      phase([第二阶段（结项验收）],[结项日期],"phase2_date",[项目预期成果],"phase-two")
    }
  }
  if part=="all" and (youth and has(s("phase-three")) or not stage and has(s("objectives")) or not training and has(s("curriculum"))) {block(width:100%,oni-export-notice("These fields belong to other project schemes: use the corresponding scheme to export the third phase, stage-art objectives, or training curriculum.","已填栏目属于其他项目类型：请切换相应项目类型导出第三阶段、舞台艺术预期目标或人才培训课程安排。","已填欄目屬於其他專案類型：請切換相應專案類型匯出第三階段、舞臺藝術預期目標或人才培訓課程安排。"))}

}
